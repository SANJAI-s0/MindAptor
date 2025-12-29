from django.contrib import admin
from .models import Topic, Question, PracticeSession

@admin.register(Topic)
class TopicAdmin(admin.ModelAdmin):
    list_display = ("title", "slug")
    prepopulated_fields = {"slug": ("title",)}
    search_fields = ("title",)

@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = ("short_text", "topic", "difficulty")
    list_filter = ("topic", "difficulty")
    search_fields = ("text",)

    def short_text(self, obj):
        return obj.text[:60]
    short_text.short_description = "Question"

@admin.register(PracticeSession)
class PracticeSessionAdmin(admin.ModelAdmin):
    list_display = ("user", "started_at", "finished_at", "score")
    list_filter = ("started_at",)
