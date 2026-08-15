from django.contrib import admin
from .models import Company


@admin.register(Company)
class CompanyAdmin(admin.ModelAdmin):
    list_display = ('name', 'owner', 'industry', 'status', 'created_at', 'updated_at')
    list_filter = ('status', 'industry', 'created_at')
    search_fields = ('name', 'description', 'industry', 'owner__email')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('owner',)

    fieldsets = (
        (None, {'fields': ('name', 'owner', 'status')}),
        ('Business Info', {
            'fields': ('description', 'industry', 'target_customer', 'business_model', 'goals'),
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
        }),
    )
