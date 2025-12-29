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
        return f"{self.topic}: {self.text[:50]}..."

class PracticeSession(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    started_at = models.DateTimeField(auto_now_add=True)
    finished_at = models.DateTimeField(null=True, blank=True)
    score = models.IntegerField(default=0)
