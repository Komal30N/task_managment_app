from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Project, ProjectMember, Task

User = get_user_model()

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'password')
        extra_kwargs = {'password': {'write_only': True}}

    def validate_email(self, value):
        from django.core.validators import validate_email
        from django.core.exceptions import ValidationError
        try:
            validate_email(value)
        except ValidationError:
            raise serializers.ValidationError("Invalid email format")
        return value

    def validate_password(self, value):
        if len(value) < 8:
            raise serializers.ValidationError("Password must be at least 8 characters long.")
        return value

    def create(self, validated_data):
        user = User.objects.create_user(**validated_data)
        return user

class ProjectMemberSerializer(serializers.ModelSerializer):
    user_detail = UserSerializer(source='user', read_only=True)
    
    class Meta:
        model = ProjectMember
        fields = ('id', 'project', 'user', 'user_detail', 'role')
        read_only_fields = ('project',)

class ProjectSerializer(serializers.ModelSerializer):
    members = ProjectMemberSerializer(many=True, read_only=True)
    
    class Meta:
        model = Project
        fields = ('id', 'name', 'description', 'tech_stack', 'created_at', 'members')

class TaskSerializer(serializers.ModelSerializer):
    assigned_to_detail = UserSerializer(source='assigned_to', read_only=True)

    class Meta:
        model = Task
        fields = ('id', 'project', 'assigned_to', 'assigned_to_detail', 'title', 'description', 'status', 'due_date', 'created_at', 'updated_at')
        read_only_fields = ('project',)

    def validate(self, data):
        # Prevent assigning tasks to non-project members
        assigned_to = data.get('assigned_to')
        # If updating, project might not be in data, so get it from instance
        project = data.get('project') or (self.instance.project if self.instance else None)
        
        if assigned_to and project:
            if not ProjectMember.objects.filter(project=project, user=assigned_to).exists():
                raise serializers.ValidationError({"assigned_to": "User is not a member of this project."})
        return data
