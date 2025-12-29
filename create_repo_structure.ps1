# create_repo_structure.ps1
# Create the MindAptor Django project scaffold and write starter files (templates, static, apps).
# Run from the directory where you want the project root created.
# Usage:
#   Open PowerShell, navigate where you want the project, then:
#   .\create_repo_structure.ps1
# This script will create the folder aptitude-site and write files (overwrites existing files).

$root = "aptitude-site"

# Directories to create
$dirs = @(
    "$root",
    "$root/aptitude_project",
    "$root/apps",
    "$root/apps/core",
    "$root/apps/core/templates",
    "$root/apps/core/templates/core",
    "$root/apps/users",
    "$root/apps/users/templates",
    "$root/apps/users/templates/users",
    "$root/apps/courses",
    "$root/apps/courses/templates",
    "$root/apps/courses/templates/courses",
    "$root/apps/practice",
    "$root/apps/practice/templates",
    "$root/apps/practice/templates/practice",
    "$root/apps/api",
    "$root/templates",
    "$root/templates/core",
    "$root/templates/practice",
    "$root/templates/courses",
    "$root/static",
    "$root/static/css",
    "$root/static/js",
    "$root/static/images",
    "$root/scripts",
    "$root/tests",
    "$root/.github",
    "$root/.github/workflows",
    "$root/apps/core/migrations",
    "$root/apps/courses/migrations",
    "$root/apps/practice/migrations",
    "$root/apps/users/migrations",
    "$root/apps/api/migrations"
)

foreach ($d in $dirs) {
    if (-not (Test-Path -Path $d)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
        Write-Host "Created directory: $d"
    } else {
        Write-Host "Exists: $d"
    }
}

# Files content map
$files = @{
    ".gitignore" = @"
# Python
__pycache__/
*.py[cod]
.venv/
venv/
*.sqlite3
.env
.env.*

# Editor/IDE
.vscode/
.idea/

# macOS
.DS_Store

# Distribution/build
dist/
build/
*.egg-info/

# Docker
docker-compose.override.yml
"@

    "README.md" = @"
# MindAptor (Aptitude learning & practice)

A modular Django application for aptitude teaching and practice. Backend and frontend are implemented using Django and Django templates.

This scaffold is branded as MindAptor.

Quick start (development)
1. Create virtualenv:
   py -3.12 -m venv .venv
   . .\.venv\Scripts\Activate.ps1   # PowerShell (Windows)
   or
   source .venv/bin/activate        # Unix-like

2. Install dependencies:
   python -m pip install --upgrade pip
   pip install -r requirements.txt

3. Copy environment file:
   cp .env.example .env
   Edit `.env` if needed (SECRET_KEY, DEBUG, DB settings).

4. Run migrations:
   python manage.py migrate

5. Create superuser:
   python manage.py createsuperuser

6. Run server:
   python manage.py runserver

Branding
- Application display name: MindAptor
- Suggested repo slug: mindaptor
- To expose SITE_NAME in templates add the context processor 'apps.core.context_processors.site' to settings.py TEMPLATES -> OPTIONS -> context_processors
"@

    "requirements.txt" = @"
Django>=4.2,<5
django-environ>=0.10.0
djangorestframework>=3.14
psycopg2-binary>=2.9
pytest>=7.0
pytest-django>=4.5
gunicorn>=20.1.0
"@

    ".env.example" = @"
# Rename to .env in dev and edit
SECRET_KEY=replace-me-with-a-secure-string
DEBUG=True
ALLOWED_HOSTS=127.0.0.1,localhost

# DB (dev uses sqlite; set DB_ENGINE to postgres for production)
DB_ENGINE=django.db.backends.sqlite3
DB_NAME=db.sqlite3
DB_USER=
DB_PASS=
DB_HOST=
DB_PORT=
"@

    "Dockerfile" = @"
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN python -m pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

COPY . .

CMD [""gunicorn"", ""aptitude_project.wsgi:application"", ""--bind"", ""0.0.0.0:8000""]
"@

    "docker-compose.yml" = @"
version: '3.8'
services:
  web:
    build: .
    command: bash -c ""python manage.py migrate --noinput && gunicorn aptitude_project.wsgi:application --bind 0.0.0.0:8000""
    ports:
      - '8000:8000'
    volumes:
      - .:/app
    environment:
      - DEBUG=1
"@

    "manage.py" = @"
#!/usr/bin/env python
import os
import sys

def main():
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'aptitude_project.settings')
    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise
    execute_from_command_line(sys.argv)

if __name__ == '__main__':
    main()
"@

    "aptitude_project/__init__.py" = @"
# Project package
"@

    "aptitude_project/settings.py" = @"
import os
from pathlib import Path
import environ

BASE_DIR = Path(__file__).resolve().parent.parent

env = environ.Env(DEBUG=(bool, False))
env_file = BASE_DIR / '.env'
if env_file.exists():
    environ.Env.read_env(env_file)

SECRET_KEY = env('SECRET_KEY', default='dev-secret-key')
DEBUG = env('DEBUG', default=True)

ALLOWED_HOSTS = env('ALLOWED_HOSTS', default='127.0.0.1,localhost').split(',')

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',

    # Third-party
    'rest_framework',

    # Local apps
    'apps.core',
    'apps.users',
    'apps.courses',
    'apps.practice',
    'apps.api',
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
]

ROOT_URLCONF = 'aptitude_project.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [BASE_DIR / 'templates'],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
                'apps.core.context_processors.site',
            ],
        },
    },
]

WSGI_APPLICATION = 'aptitude_project.wsgi.application'
ASGI_APPLICATION = 'aptitude_project.asgi.application'

DB_ENGINE = env('DB_ENGINE', default='django.db.backends.sqlite3')
if DB_ENGINE == 'django.db.backends.sqlite3':
    DATABASES = {
        'default': {
            'ENGINE': 'django.db.backends.sqlite3',
            'NAME': BASE_DIR / env('DB_NAME', default='db.sqlite3'),
        }
    }
else:
    DATABASES = {
        'default': {
            'ENGINE': DB_ENGINE,
            'NAME': env('DB_NAME'),
            'USER': env('DB_USER'),
            'PASSWORD': env('DB_PASS'),
            'HOST': env('DB_HOST'),
            'PORT': env('DB_PORT'),
        }
    }

AUTH_PASSWORD_VALIDATORS = [
    {'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator'},
    {'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator'},
    {'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator'},
    {'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator'},
]

LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'UTC'
USE_I18N = True
USE_TZ = True

STATIC_URL = '/static/'
STATICFILES_DIRS = [BASE_DIR / 'static']
STATIC_ROOT = BASE_DIR / 'staticfiles'

DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'
"@

    "aptitude_project/urls.py" = @"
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
"@

    "aptitude_project/wsgi.py" = @"
import os
from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'aptitude_project.settings')
application = get_wsgi_application()
"@

    "aptitude_project/asgi.py" = @"
import os
from django.core.asgi import get_asgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'aptitude_project.settings')
application = get_asgi_application()
"@

    "apps/core/__init__.py" = @"
# core app package
"@

    "apps/core/apps.py" = @"
from django.apps import AppConfig

class CoreConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'apps.core'
"@

    "apps/core/urls.py" = @"
from django.urls import path
from . import views

app_name = 'core'

urlpatterns = [
    path('', views.HomeView.as_view(), name='home'),
]
"@

    "apps/core/views.py" = @"
from django.views.generic import TemplateView
from apps.practice.models import Topic

class HomeView(TemplateView):
    template_name = 'core/home.html'

    def get_context_data(self, **kwargs):
        ctx = super().get_context_data(**kwargs)
        # show a few featured practice topics
        ctx['featured_topics'] = [
            {'title': 'Time & Work', 'slug': 'time-work'},
            {'title': 'Probability', 'slug': 'probability'},
            {'title': 'Number Series', 'slug': 'number-series'},
        ]
        return ctx
"@

    "apps/core/context_processors.py" = @"
# Optional: exposes SITE_NAME to templates as {{ SITE_NAME }}
def site(request):
    return { 'SITE_NAME': 'MindAptor' }
"@

    "apps/core/templates/core/home.html" = @"
{% extends 'base.html' %}
{% block title %}Home - MindAptor{% endblock %}
{% block content %}
<div class='hero card' data-aos='fade-up'>
  <div class='hero-left'>
    <h1>Welcome to MindAptor</h1>
    <p>Practice placement-level aptitude topics with notes and tests.</p>
    <p class='small muted'>Structured lessons, practice questions, and timed tests to help you prepare for placements and competitive exams.</p>
  </div>
  <div class='hero-right'>
    <a class='button' href='{% url 'practice:topic_list' %}' style='display:inline-block;margin-top:12px;padding:10px 16px;background:var(--accent);color:#fff;border-radius:8px;text-decoration:none;font-weight:700;'>Start Practicing</a>
  </div>
</div>

<h2 style='margin-top:28px'>Featured topics</h2>
<div class='grid'>
  <a class='topic-card' href='{% url 'practice:topic_detail' 'time-work' %}' data-aos='fade-up' data-aos-delay='50'>
    <h3>Time & Work</h3>
    <p class='muted'>Classic time & work problems — formulas and shortcut methods for quick answers.</p>
  </a>

  <a class='topic-card' href='{% url 'practice:topic_detail' 'probability' %}' data-aos='fade-up' data-aos-delay='100'>
    <h3>Probability</h3>
    <p class='muted'>Placement-style probability questions with step-by-step solutions.</p>
  </a>

  <a class='topic-card' href='{% url 'practice:topic_detail' 'number-series' %}' data-aos='fade-up' data-aos-delay='150'>
    <h3>Number Series</h3>
    <p class='muted'>Series patterns, spotting rules, and time-saving techniques for tests.</p>
  </a>
</div>
{% endblock %}
"@

    "apps/users/__init__.py" = @"
# users app package
"@

    "apps/users/models.py" = @"
from django.db import models
from django.contrib.auth.models import User

class Profile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE)
    bio = models.TextField(blank=True)
    avatar = models.URLField(blank=True)

    def __str__(self):
        return f'Profile: {self.user.username}'
"@

    "apps/users/forms.py" = @"
from django import forms
from django.contrib.auth.forms import AuthenticationForm

class LoginForm(AuthenticationForm):
    username = forms.CharField(max_length=150, widget=forms.TextInput(attrs={'autofocus': True}))
    password = forms.CharField(label='Password', widget=forms.PasswordInput)
"@

    "apps/users/views.py" = @"
from django.views.generic import TemplateView
from django.contrib.auth.mixins import LoginRequiredMixin

class ProfileView(LoginRequiredMixin, TemplateView):
    template_name = 'users/profile.html'
"@

    "apps/users/urls.py" = @"
from django.urls import path
from . import views

app_name = 'users'

urlpatterns = [
    path('profile/', views.ProfileView.as_view(), name='profile'),
]
"@

    "apps/users/templates/users/login.html" = @"
{% extends 'base.html' %}
{% block title %}Login{% endblock %}
{% block content %}
<h2>Login</h2>
<form method='post'>{% csrf_token %}
  {{ form.non_field_errors }}
  <div>
    {{ form.username.label_tag }} {{ form.username }}
  </div>
  <div>
    {{ form.password.label_tag }} {{ form.password }}
  </div>
  <button type='submit'>Login</button>
</form>
{% endblock %}
"@

    "apps/users/templates/users/profile.html" = @"
{% extends 'base.html' %}
{% block title %}Profile{% endblock %}
{% block content %}
<h2>Your Profile</h2>
<p>Username: {{ request.user.username }}</p>
<p>Email: {{ request.user.email }}</p>
{% endblock %}
"@

    "apps/courses/__init__.py" = @"
# courses app package
"@

    "apps/courses/models.py" = @"
from django.db import models

class Course(models.Model):
    title = models.CharField(max_length=200)
    slug = models.SlugField(unique=True)
    description = models.TextField(blank=True)

    def __str__(self):
        return self.title

class Lesson(models.Model):
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name='lessons')
    title = models.CharField(max_length=200)
    content = models.TextField()

    def __str__(self):
        return f'{self.course.title} - {self.title}'
"@

    "apps/courses/views.py" = @"
from django.views.generic import ListView, DetailView
from .models import Course

class CourseListView(ListView):
    model = Course
    template_name = 'courses/index.html'
    context_object_name = 'courses'

class CourseDetailView(DetailView):
    model = Course
    template_name = 'courses/detail.html'
    context_object_name = 'course'
    slug_field = 'slug'
    slug_url_kwarg = 'slug'
"@

    "apps/courses/urls.py" = @"
from django.urls import path
from . import views

app_name = 'courses'

urlpatterns = [
    path('', views.CourseListView.as_view(), name='index'),
    path('<slug:slug>/', views.CourseDetailView.as_view(), name='detail'),
]
"@

    "apps/courses/templates/courses/index.html" = @"
{% extends 'base.html' %}
{% block title %}Courses{% endblock %}
{% block content %}
<h2 data-aos='fade-up'>Courses</h2>
<ul class='list' data-aos='fade-up' data-aos-delay='60'>
  {% for c in courses %}
    <li><a href='{% url 'courses:detail' c.slug %}'>{{ c.title }}</a></li>
  {% empty %}
    <li class='small muted'>No courses yet. Add some in the admin.</li>
  {% endfor %}
</ul>
{% endblock %}
"@

    "apps/courses/templates/courses/detail.html" = @"
{% extends 'base.html' %}
{% block title %}{{ course.title }}{% endblock %}
{% block content %}
<h2>{{ course.title }}</h2>
<p>{{ course.description }}</p>
<h3>Lessons</h3>
<ul>
  {% for lesson in course.lessons.all %}
    <li>{{ lesson.title }}</li>
  {% empty %}
    <li class='small muted'>No lessons yet.</li>
  {% endfor %}
</ul>
{% endblock %}
"@

    "apps/practice/__init__.py" = @"
# practice app package
"@

    "apps/practice/models.py" = @"
from django.db import models
from django.contrib.auth import get_user_model

User = get_user_model()

class Topic(models.Model):
    title = models.CharField(max_length=200)
    slug = models.SlugField(unique=True)
    description = models.TextField(blank=True)

    def __str__(self):
        return self.title

class Question(models.Model):
    DIFFICULTY = [('E','Easy'),('M','Medium'),('H','Hard')]
    topic = models.ForeignKey(Topic, on_delete=models.CASCADE, related_name='questions')
    text = models.TextField()
    choice_a = models.CharField(max_length=400)
    choice_b = models.CharField(max_length=400)
    choice_c = models.CharField(max_length=400, blank=True)
    choice_d = models.CharField(max_length=400, blank=True)
    correct = models.CharField(max_length=1, choices=[('A','A'),('B','B'),('C','C'),('D','D')])
    difficulty = models.CharField(max_length=1, choices=DIFFICULTY, default='M')

    def __str__(self):
        return f'{self.topic}: {self.text[:50]}...'

class PracticeSession(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    started_at = models.DateTimeField(auto_now_add=True)
    finished_at = models.DateTimeField(null=True, blank=True)
    score = models.IntegerField(default=0)
"@

    "apps/practice/views.py" = @"
from django.views.generic import ListView, DetailView
from .models import Topic, Question

class TopicListView(ListView):
    model = Topic
    template_name = 'practice/topic_list.html'
    context_object_name = 'topics'

class TopicDetailView(DetailView):
    model = Topic
    template_name = 'practice/topic_detail.html'
    context_object_name = 'topic'
    slug_field = 'slug'
    slug_url_kwarg = 'slug'

class QuestionDetailView(DetailView):
    model = Question
    template_name = 'practice/question_detail.html'
    context_object_name = 'question'
"@

    "apps/practice/urls.py" = @"
from django.urls import path
from . import views

app_name = 'practice'

urlpatterns = [
    path('', views.TopicListView.as_view(), name='topic_list'),
    path('topic/<slug:slug>/', views.TopicDetailView.as_view(), name='topic_detail'),
    path('question/<int:pk>/', views.QuestionDetailView.as_view(), name='question_detail'),
]
"@

    "apps/practice/templates/practice/topic_list.html" = @"
{% extends 'base.html' %}
{% block title %}Practice Topics{% endblock %}
{% block content %}
<h2 data-aos='fade-up'>Practice Topics</h2>
<ul class='list' data-aos='fade-up' data-aos-delay='60'>
  {% for t in topics %}
    <li><a href='{% url 'practice:topic_detail' t.slug %}'>{{ t.title }}</a></li>
  {% empty %}
    <li class='small muted'>No topics found.</li>
  {% endfor %}
</ul>
{% endblock %}
"@

    "apps/practice/templates/practice/topic_detail.html" = @"
{% extends 'base.html' %}
{% block title %}{{ topic.title }}{% endblock %}
{% block content %}
<h2>{{ topic.title }}</h2>
<p>{{ topic.description }}</p>

<h3>Questions</h3>
<ul>
  {% for q in topic.questions.all %}
    <li><a href='{% url 'practice:question_detail' q.pk %}'>{{ q.text|truncatechars:80 }}</a> — {{ q.get_difficulty_display }}</li>
  {% empty %}
    <li>No questions for this topic yet.</li>
  {% endfor %}
</ul>
{% endblock %}
"@

    "apps/practice/templates/practice/question_detail.html" = @"
{% extends 'base.html' %}
{% block title %}Question{% endblock %}
{% block content %}
<h2>Question</h2>
<p>{{ question.text }}</p>
<form method='post'>
  {% csrf_token %}
  <div><label><input type='radio' name='choice' value='A'> A) {{ question.choice_a }}</label></div>
  <div><label><input type='radio' name='choice' value='B'> B) {{ question.choice_b }}</label></div>
  {% if question.choice_c %}<div><label><input type='radio' name='choice' value='C'> C) {{ question.choice_c }}</label></div>{% endif %}
  {% if question.choice_d %}<div><label><input type='radio' name='choice' value='D'> D) {{ question.choice_d }}</label></div>{% endif %}
  <button type='submit'>Submit</button>
</form>
{% endblock %}
"@

    "apps/api/__init__.py" = @"
# api app package
"@

    "apps/api/serializers.py" = @"
from rest_framework import serializers
from apps.practice.models import Topic, Question
from apps.courses.models import Course, Lesson

class TopicSerializer(serializers.ModelSerializer):
    class Meta:
        model = Topic
        fields = ['id', 'title', 'slug', 'description']

class QuestionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Question
        fields = ['id', 'topic', 'text', 'choice_a', 'choice_b', 'choice_c', 'choice_d', 'difficulty']

class CourseSerializer(serializers.ModelSerializer):
    class Meta:
        model = Course
        fields = ['id', 'title', 'slug', 'description']

class LessonSerializer(serializers.ModelSerializer):
    class Meta:
        model = Lesson
        fields = ['id', 'course', 'title', 'content']
"@

    "apps/api/urls.py" = @"
from django.urls import path, include
from rest_framework import routers, viewsets
from .serializers import TopicSerializer, QuestionSerializer, CourseSerializer, LessonSerializer
from apps.practice.models import Topic, Question
from apps.courses.models import Course, Lesson

class TopicViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Topic.objects.all()
    serializer_class = TopicSerializer

class QuestionViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Question.objects.all()
    serializer_class = QuestionSerializer

class CourseViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Course.objects.all()
    serializer_class = CourseSerializer

class LessonViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Lesson.objects.all()
    serializer_class = LessonSerializer

router = routers.DefaultRouter()
router.register(r'topics', TopicViewSet, basename='topic')
router.register(r'questions', QuestionViewSet, basename='question')
router.register(r'courses', CourseViewSet, basename='course')
router.register(r'lessons', LessonViewSet, basename='lesson')

urlpatterns = [
    path('', include(router.urls)),
]
"@

    "templates/base.html" = @"
{% load static %}
<!doctype html>
<html lang='en'>
<head>
  <meta charset='utf-8' />
  <meta name='viewport' content='width=device-width,initial-scale=1' />
  <title>{% block title %}MindAptor — Aptitude Practice{% endblock %}</title>

  <!-- Google Font (free) -->
  <link href='https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap' rel='stylesheet'>

  <!-- AOS (Animate on Scroll) - CDN -->
  <link href='https://unpkg.com/aos@2.3.1/dist/aos.css' rel='stylesheet'>

  <!-- Main stylesheet -->
  <link rel='stylesheet' href='{% static 'css/main.css' %}'>

  <!-- favicon (SVG for dev) -->
  <link rel='icon' type='image/svg+xml' href='{% static 'images/favicon.svg' %}' />
  <link rel='alternate icon' href='{% static 'images/favicon.png' %}' />
  <link rel='shortcut icon' href='{% static 'images/favicon.ico' %}' />
</head>
<body>
  <header class='site-header'>
    <div class='container header-inner'>
      <a class='brand' href='{% url 'core:home' %}'>MindAptor<span class='brand-accent'>.</span></a>

      <button id='nav-toggle' aria-expanded='false' aria-controls='main-nav' class='nav-toggle'>
        <span class='bar'></span><span class='bar'></span><span class='bar'></span>
        <span class='sr-only'>Toggle navigation</span>
      </button>

      <nav id='main-nav' class='main-nav' aria-label='Main navigation'>
        <ul>
          <li><a href='{% url 'core:home' %}'>Home</a></li>
          <li><a href='{% url 'practice:topic_list' %}'>Practice</a></li>
          <li><a href='{% url 'courses:index' %}'>Courses</a></li>
          {% if request.user.is_authenticated %}
            <li><a href='{% url 'users:profile' %}'>Profile</a></li>
            <li><a href='{% url 'admin:logout' %}'>Logout</a></li>
          {% else %}
            <li><a href='{% url 'admin:login' %}'>Login</a></li>
          {% endif %}
        </ul>
      </nav>
    </div>
  </header>

  <main class='site-main'>
    <div class='container'>
      {% block content %}{% endblock %}
    </div>
  </main>

  <footer class='site-footer'>
    <div class='container footer-inner'>
      <small>&copy; {% now 'Y' %} MindAptor</small>
      <div class='footer-links'>
        <a href='#'>Privacy</a>
        <a href='#'>Terms</a>
      </div>
    </div>
  </footer>

  <!-- AOS library -->
  <script src='https://unpkg.com/aos@2.3.1/dist/aos.js'></script>

  <!-- Main JS -->
  <script src='{% static 'js/main.js' %}'></script>
</body>
</html>
"@

    "static/css/main.css" = @"
/* MindAptor main stylesheet (improved UI + animations) */
:root{
  --bg:#f5f7fb;
  --card:#ffffff;
  --muted:#6b7280;
  --accent:#0ea5a4;
  --accent-2:#2563eb;
  --radius:12px;
  --max-width:1100px;
  --container-padding:24px;
  --shadow-sm: 0 6px 18px rgba(16,24,40,0.06);
  --shadow-md: 0 12px 30px rgba(16,24,40,0.08);
  font-family: 'Inter', system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial;
  color-scheme: light;
}

*{box-sizing:border-box}
html,body{height:100%}
body{
  margin:0;
  background:var(--bg);
  color:#0f172a;
  -webkit-font-smoothing:antialiased;
  -moz-osx-font-smoothing:grayscale;
  line-height:1.5;
  font-size:16px;
}

/* container */
.container{
  max-width:var(--max-width);
  margin:0 auto;
  padding:var(--container-padding);
}

/* header */
.site-header{
  background:linear-gradient(180deg, rgba(255,255,255,0.6), rgba(255,255,255,0.5));
  backdrop-filter: blur(6px);
  border-bottom:1px solid rgba(15,23,42,0.04);
  position:sticky;
  top:0;
  z-index:50;
}
.header-inner{
  display:flex;
  align-items:center;
  gap:20px;
  justify-content:space-between;
  padding:18px 0;
}
.brand{
  font-weight:800;
  font-size:20px;
  letter-spacing:0.2px;
  text-decoration:none;
  color:var(--accent);
}
.brand-accent{
  color:var(--accent-2);
}

/* nav */
.main-nav ul{
  list-style:none;
  margin:0;
  padding:0;
  display:flex;
  gap:18px;
  align-items:center;
}
.main-nav a{
  text-decoration:none;
  color:var(--muted);
  padding:8px 12px;
  border-radius:8px;
  transition:all 180ms ease;
  font-weight:600;
}
.main-nav a:hover,
.main-nav a:focus{
  color:var(--accent-2);
  background:rgba(37,99,235,0.06);
  transform:translateY(-2px);
}

/* nav toggle (mobile) */
.nav-toggle{
  display:none;
  background:none;
  border:0;
  padding:8px;
  cursor:pointer;
}
.nav-toggle .bar{
  display:block;
  width:20px;height:2px;margin:4px 0;background:var(--muted);border-radius:2px;transition:all 200ms ease;
}
.sr-only{position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip:rect(0,0,0,0);white-space:nowrap;border:0}

/* main area */
.site-main{padding:32px 0}
.card{
  background:var(--card);
  border-radius:var(--radius);
  padding:22px;
  box-shadow:var(--shadow-sm);
  transition:transform 220ms ease, box-shadow 220ms ease;
}
.card:hover{ transform: translateY(-6px); box-shadow:var(--shadow-md); }

/* hero */
.hero{
  display:flex;
  gap:24px;
  align-items:center;
  background:transparent;
  padding:28px;
  border-radius:var(--radius);
}
.hero .hero-left{flex:1}
.hero h1{font-size:34px;margin:0 0 10px}
.hero p{color:var(--muted);margin:0 0 18px}

/* featured grid */
.grid{
  display:grid;
  grid-template-columns:repeat(auto-fit, minmax(240px, 1fr));
  gap:18px;
  margin-top:18px;
}
.topic-card{
  padding:18px;
  border-radius:12px;
  background:linear-gradient(180deg, rgba(255,255,255,0.9), rgba(247,250,255,0.9));
  transition:transform 180ms ease, box-shadow 180ms ease;
  cursor:pointer;
  border-left: 4px solid rgba(14,165,164,0.12);
}
.topic-card:hover{
  transform:translateY(-6px) scale(1.02);
  box-shadow:var(--shadow-md);
}
.topic-card h3{margin:0 0 6px}
.topic-card p{margin:0;color:var(--muted)}

/* list styles for courses/practice lists */
.list{
  list-style:none;
  padding:0;margin:0;
  display:grid;gap:12px;
}
.list li a{
  display:block;
  padding:14px 16px;
  background:linear-gradient(180deg,#fff,#fbfdff);
  border-radius:10px;
  text-decoration:none;color:#0f172a;font-weight:600;
  box-shadow: 0 6px 14px rgba(2,6,23,0.04);
  transition:transform 160ms ease, box-shadow 160ms ease;
  border-left: 4px solid transparent;
}
.list li a:hover{ transform:translateY(-4px); box-shadow:var(--shadow-md); border-left-color: var(--accent); }

/* footer */
.site-footer{ margin-top:36px; padding:18px 0; color:var(--muted) }
.footer-inner{ display:flex; align-items:center; justify-content:space-between; gap:12px }

/* responsive */
@media (max-width:900px){
  .hero{ flex-direction:column; align-items:flex-start; }
  .nav-toggle{display:inline-flex}
  .main-nav{ display:none; position:absolute; right:18px; top:68px; background:var(--card); border-radius:10px; box-shadow:var(--shadow-md); }
  .main-nav ul{ flex-direction:column; padding:10px; gap:8px; }
  .main-nav.open{ display:block; }
}

/* subtle focus */
a:focus, button:focus { outline: 3px solid rgba(14,165,164,0.12); outline-offset:4px; border-radius:8px; }

/* small utility */
.muted{ color:var(--muted); font-size:0.95rem; }
.small{ font-size:0.9rem; color:var(--muted) }
"@

    "static/js/main.js" = @"
document.addEventListener('DOMContentLoaded', function () {
  // AOS init (Animate on Scroll)
  if (typeof AOS !== 'undefined') {
    AOS.init({
      duration: 600,
      once: true,
      easing: 'ease-out-cubic'
    });
  }

  // Mobile nav toggle
  const toggle = document.getElementById('nav-toggle');
  const nav = document.getElementById('main-nav');
  if (toggle && nav) {
    toggle.addEventListener('click', function () {
      const isOpen = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    });
  }

  // keyboard accessibility: close nav on escape
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && nav && nav.classList.contains('open')) {
      nav.classList.remove('open');
      if (toggle) toggle.setAttribute('aria-expanded', 'false');
    }
  });

  // Add little entrance animation to cards when clicked (micro-interaction)
  document.querySelectorAll('.topic-card, .list li a').forEach(el => {
    el.addEventListener('mousedown', () => {
      el.style.transform = 'scale(0.995)';
    });
    el.addEventListener('mouseup', () => {
      el.style.transform = '';
    });
    el.addEventListener('mouseleave', () => {
      el.style.transform = '';
    });
  });
});
"@

    "static/images/favicon.svg" = @"
<?xml version='1.0' encoding='UTF-8'?>
<svg width='64' height='64' viewBox='0 0 24 24' fill='none' xmlns='http://www.w3.org/2000/svg'>
  <rect width='24' height='24' rx='5' fill='#0ea5a4'/>
  <path d='M6 16c1.333-2.667 4-4 6-4s4.667 1.333 6 4' stroke='#fff' stroke-width='1.5' stroke-linecap='round' stroke-linejoin='round'/>
  <circle cx='12' cy='8' r='2.2' fill='#fff'/>
</svg>
"@

    "scripts/setup_dev.sh" = @"
#!/usr/bin/env bash
set -e
python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
cp .env.example .env || true
python manage.py migrate
echo 'Run \"python manage.py createsuperuser\" to make an admin account.'
"@

    "tests/test_basic.py" = @"
import pytest
from django.urls import reverse

@pytest.mark.django_db
def test_homepage(client):
    url = reverse('core:home')
    resp = client.get(url)
    assert resp.status_code == 200
    assert b'Welcome to MindAptor' in resp.content
"@

    ".github/workflows/ci.yml" = @"
name: Django CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v4
        with:
          python-version: 3.12
      - name: Install deps
        run: pip install -r requirements.txt
      - name: Run migrations & tests
        env:
          DB_ENGINE: django.db.backends.sqlite3
        run: |
          python manage.py migrate
          pytest -q
"@

    "apps/practice/admin.py" = @"
from django.contrib import admin
from .models import Topic, Question, PracticeSession

@admin.register(Topic)
class TopicAdmin(admin.ModelAdmin):
    list_display = ('title', 'slug')
    prepopulated_fields = {'slug': ('title',)}
    search_fields = ('title',)

@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = ('short_text', 'topic', 'difficulty')
    list_filter = ('topic', 'difficulty')
    search_fields = ('text',)

    def short_text(self, obj):
        return obj.text[:60]
    short_text.short_description = 'Question'

@admin.register(PracticeSession)
class PracticeSessionAdmin(admin.ModelAdmin):
    list_display = ('user', 'started_at', 'finished_at', 'score')
"@

    "apps/courses/admin.py" = @"
from django.contrib import admin
from .models import Course, Lesson

@admin.register(Course)
class CourseAdmin(admin.ModelAdmin):
    list_display = ('title', 'slug')
    prepopulated_fields = {'slug': ('title',)}
    search_fields = ('title',)

@admin.register(Lesson)
class LessonAdmin(admin.ModelAdmin):
    list_display = ('title', 'course')
    search_fields = ('title',)
"@
}

# Write files
foreach ($relPath in $files.Keys) {
    $fullPath = Join-Path $root $relPath
    $dir = Split-Path $fullPath -Parent
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $content = $files[$relPath]
    # Write the file with UTF8 encoding
    Set-Content -Path $fullPath -Value $content -Encoding UTF8 -Force
    Write-Host "Wrote: $fullPath"
}

# Make manage.py executable (on Unix) - safe on Windows too
try {
    icacls "$root\manage.py" | Out-Null
} catch {
    # ignore
}

Write-Host "`nProject scaffold created at: $root"
Write-Host "Next steps:"
Write-Host " - cd $root"
Write-Host " - py -3.12 -m venv .venv   # if you want a fresh venv with Python 3.12"
Write-Host " - . .\.venv\Scripts\Activate.ps1"
Write-Host " - python -m pip install --upgrade pip"
Write-Host " - python -m pip install -r requirements.txt"
Write-Host " - python manage.py migrate"
Write-Host " - python manage.py createsuperuser"
Write-Host " - python manage.py runserver"
