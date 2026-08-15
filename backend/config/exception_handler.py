from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status


def api_exception_handler(exc, context):
    """
    Custom exception handler for DRF.
    Standardizes error response format.
    """
    response = exception_handler(exc, context)

    if response is not None:
        custom_response_data = {
            'success': False,
            'message': str(exc),
            'errors': response.data,
        }
        response.data = custom_response_data

    return response
