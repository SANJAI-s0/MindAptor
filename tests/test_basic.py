import pytest
from django.urls import reverse

@pytest.mark.django_db
def test_homepage(client):
    url = reverse('core:home')
    resp = client.get(url)
    assert resp.status_code == 200
    assert b"Welcome to Aptitude Practice" in resp.content
