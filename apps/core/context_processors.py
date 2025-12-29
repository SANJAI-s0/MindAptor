# Optional: exposes SITE_NAME to templates as {{ SITE_NAME }}
def site(request):
    return {
        'SITE_NAME': 'MindAptor'
    }
