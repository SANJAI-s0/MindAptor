#!/usr/bin/env bash
set -e
python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
cp .env.example .env || true
python manage.py migrate
echo "Run 'python manage.py createsuperuser' to make an admin account."
