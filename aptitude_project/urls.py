from django.contrib import admin
from django.urls import path, include
from django.views.generic import RedirectView

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', include('apps.core.urls')),
    path('users/', include('apps.users.urls')),
    path('courses/', include('apps.courses.urls')),
    path('practice/', include('apps.practice.urls')),
    path('api/', include('apps.api.urls')),
    path('', RedirectView.as_view(pattern_name='core:home', permanent=False)),
]
