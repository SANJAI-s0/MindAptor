from django.views.generic import TemplateView

class HomeView(TemplateView):
    template_name = "core/home.html"

    def get_context_data(self, **kwargs):
        ctx = super().get_context_data(**kwargs)
        ctx['featured_topics'] = [
            {'title': 'Time & Work', 'slug': 'time-work'},
            {'title': 'Probability', 'slug': 'probability'},
            {'title': 'Number Series', 'slug': 'number-series'},
        ]
        return ctx
