from django.urls import path
from . import views

app_name = 'practice'

urlpatterns = [
    path('', views.TopicListView.as_view(), name='topic_list'),
    path('topic/<slug:slug>/', views.TopicDetailView.as_view(), name='topic_detail'),
    path('question/<int:pk>/', views.QuestionDetailView.as_view(), name='question_detail'),
]
