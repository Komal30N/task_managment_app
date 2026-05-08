from rest_framework import viewsets, permissions, status, generics
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.decorators import action
from django.contrib.auth import get_user_model
from django.shortcuts import get_object_or_404
from .models import Project, ProjectMember, Task
from .serializers import UserSerializer, ProjectSerializer, ProjectMemberSerializer, TaskSerializer
from .permissions import IsProjectAdmin, IsProjectMember

User = get_user_model()

class SignupView(generics.CreateAPIView):
    queryset = User.objects.all()
    permission_classes = (permissions.AllowAny,)
    serializer_class = UserSerializer

class ProjectViewSet(viewsets.ModelViewSet):
    serializer_class = ProjectSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Project.objects.filter(members__user=self.request.user).distinct()

    def get_permissions(self):
        if self.action == 'destroy':
            self.permission_classes = [permissions.IsAuthenticated, IsProjectAdmin]
        else:
            self.permission_classes = [permissions.IsAuthenticated]
        return super().get_permissions()

    def perform_create(self, serializer):
        project = serializer.save()
        ProjectMember.objects.create(project=project, user=self.request.user, role='Admin')

    @action(detail=True, methods=['post'], url_path='add-member', permission_classes=[permissions.IsAuthenticated, IsProjectAdmin])
    def add_member(self, request, pk=None):
        project = self.get_object()
        user_id = request.data.get('user_id')
        role = request.data.get('role', 'Member')

        if not user_id:
            return Response({'error': 'user_id is required'}, status=status.HTTP_400_BAD_REQUEST)

        user = get_object_or_404(User, id=user_id)
        
        if ProjectMember.objects.filter(project=project, user=user).exists():
            return Response({'error': 'User is already a member'}, status=status.HTTP_400_BAD_REQUEST)

        member = ProjectMember.objects.create(project=project, user=user, role=role)
        serializer = ProjectMemberSerializer(member)
        return Response(serializer.data, status=status.HTTP_201_CREATED)

    @action(detail=True, methods=['post'], url_path='remove-member', permission_classes=[permissions.IsAuthenticated, IsProjectAdmin])
    def remove_member(self, request, pk=None):
        project = self.get_object()
        user_id = request.data.get('user_id')

        if not user_id:
            return Response({'error': 'user_id is required'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            member = ProjectMember.objects.get(project=project, user_id=user_id)
            if member.role == 'Admin' and ProjectMember.objects.filter(project=project, role='Admin').count() == 1:
                return Response({'error': 'Cannot remove the last admin'}, status=status.HTTP_400_BAD_REQUEST)
            member.delete()
            return Response(status=status.HTTP_204_NO_CONTENT)
        except ProjectMember.DoesNotExist:
            return Response({'error': 'User is not a member'}, status=status.HTTP_404_NOT_FOUND)

    @action(detail=True, methods=['post'], url_path='remove-completed-tasks', permission_classes=[permissions.IsAuthenticated, IsProjectAdmin])
    def remove_completed_tasks(self, request, pk=None):
        project = self.get_object()
        deleted_count, _ = Task.objects.filter(project=project, status='Completed').delete()
        return Response({'message': f'Removed {deleted_count} completed tasks.'}, status=status.HTTP_200_OK)

class TaskViewSet(viewsets.ModelViewSet):
    serializer_class = TaskSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Task.objects.filter(project__members__user=self.request.user)

    def get_permissions(self):
        if self.action in ['create', 'destroy']:
            self.permission_classes = [permissions.IsAuthenticated, IsProjectAdmin]
        else:
            self.permission_classes = [permissions.IsAuthenticated, IsProjectMember]
        return super().get_permissions()

    def perform_create(self, serializer):
        project_id = self.request.data.get('project')
        project = get_object_or_404(Project, id=project_id)
        if not ProjectMember.objects.filter(project=project, user=self.request.user, role='Admin').exists():
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied("Only project admins can create tasks.")
        
        serializer.save(project=project)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        instance = self.get_object()
        
        member = ProjectMember.objects.get(project=instance.project, user=request.user)
        if member.role != 'Admin':
            if instance.assigned_to != request.user:
                return Response({'error': 'You can only update your assigned tasks'}, status=status.HTTP_403_FORBIDDEN)
            allowed_fields = set(['status'])
            request_data_keys = set(request.data.keys())
            if not request_data_keys.issubset(allowed_fields):
                 return Response({'error': 'Members can only update task status'}, status=status.HTTP_403_FORBIDDEN)

        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)
        return Response(serializer.data)

class DashboardView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        user = request.user
        tasks = Task.objects.filter(project__members__user=user)
        
        total_tasks = tasks.count()
        completed_tasks = tasks.filter(status='Completed').count()
        pending_tasks = tasks.filter(status='Pending').count()
        
        from django.utils import timezone
        overdue_tasks = tasks.filter(due_date__lt=timezone.now().date(), status__in=['Pending', 'In Progress']).count()
        user_assigned_tasks = tasks.filter(assigned_to=user).count()

        return Response({
            'total_tasks': total_tasks,
            'completed_tasks': completed_tasks,
            'pending_tasks': pending_tasks,
            'overdue_tasks': overdue_tasks,
            'user_assigned_tasks': user_assigned_tasks
        })
