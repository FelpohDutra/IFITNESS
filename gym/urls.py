from django.urls import path
from . import views

#pagina inicial (home)
urlpatterns = [
    path('', views.home, name='home'),
    path('cadastrar/', views.cadastrar, name='cadastro'),
    path('agendar/', views.agendar_experimental, name='agendamento'),
    path('area-aluno/', views.area_aluno, name='area_aluno'),
]