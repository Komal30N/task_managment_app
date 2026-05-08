from rest_framework import permissions
from .models import ProjectMember, Task

class IsProjectAdmin(permissions.BasePermission):
    """
    Custom permission to only allow project admins to edit it.
    """
    def has_object_permission(self, request, view, obj):
        # obj could be a Project or a Task
        if getattr(obj, 'project', None):
            project = obj.project
        else:
            project = obj

        try:
            member = ProjectMember.objects.get(project=project, user=request.user)
            return member.role == 'Admin'
        except ProjectMember.DoesNotExist:
            return False

class IsProjectMember(permissions.BasePermission):
    """
    Custom permission to allow any project member to view/interact.
    """
    def has_object_permission(self, request, view, obj):
        if getattr(obj, 'project', None):
            project = obj.project
        else:
            project = obj

        return ProjectMember.objects.filter(project=project, user=request.user).exists()
