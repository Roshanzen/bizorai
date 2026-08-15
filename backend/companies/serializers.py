from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Company

User = get_user_model()


class CompanySerializer(serializers.ModelSerializer):
    owner_email = serializers.EmailField(source='owner.email', read_only=True)
    owner_name = serializers.CharField(source='owner.name', read_only=True)

    class Meta:
        model = Company
        fields = [
            'id',
            'owner',
            'owner_email',
            'owner_name',
            'name',
            'description',
            'industry',
            'target_customer',
            'business_model',
            'goals',
            'status',
            'created_at',
            'updated_at',
        ]
        read_only_fields = ['id', 'owner', 'owner_email', 'owner_name', 'created_at', 'updated_at']

    def validate_name(self, value):
        if not value or not value.strip():
            raise serializers.ValidationError('Company name is required.')
        if len(value.strip()) < 2:
            raise serializers.ValidationError('Company name must be at least 2 characters.')
        return value.strip()

    def validate_description(self, value):
        if value and len(value) > 5000:
            raise serializers.ValidationError('Description cannot exceed 5000 characters.')
        return value
