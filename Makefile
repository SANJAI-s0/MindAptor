.PHONY: run migrate createsuperuser test

run:
	python manage.py runserver

migrate:
	python manage.py migrate

createsuperuser:
	python manage.py createsuperuser

test:
	pytest -q
