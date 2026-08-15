import os
from django.db import models
from django.conf import settings


class Company(models.Model):
    """
    Company model representing a business owned by a user.
    """
    STATUS_CHOICES = [
        ('active', 'Active'),
        ('inactive', 'Inactive'),
        ('archived', 'Archived'),
    ]

    owner = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='companies',
        help_text='The user who owns this company.'
    )
    name = models.CharField(max_length=255)
    description = models.TextField(blank=True, default='')
    industry = models.CharField(max_length=255, blank=True, default='')
    target_customer = models.TextField(blank=True, default='')
    business_model = models.TextField(blank=True, default='')
    goals = models.TextField(blank=True, default='')
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='active')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'companies'
        verbose_name = 'Company'
        verbose_name_plural = 'Companies'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['owner', '-created_at']),
            models.Index(fields=['status']),
        ]

    def __str__(self):
        return self.name
