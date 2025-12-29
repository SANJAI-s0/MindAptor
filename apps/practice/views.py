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
