# MindAptor (Aptitude learning & practice)

A modular Django application for aptitude teaching and practice. Backend and frontend are implemented using Django and Django templates.

This scaffold is now branded as "MindAptor".

---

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

---

Branding
- Application display name: MindAptor
- Suggested repo slug: mindaptor
- Suggested primary Python/Django app package (if you want a named app): apps.mindaptor

---

Notes
- To use SITE_NAME in templates, add the provided context processor and include it in TEMPLATES -> OPTIONS -> context_processors in aptitude_project/settings.py:
  'apps.core.context_processors.site',
- For production, add a proper favicon.ico and optimized assets. This repo includes a dev SVG favicon (static/images/favicon.svg).

---
