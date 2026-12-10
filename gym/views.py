from django.shortcuts import render, redirect
from django.contrib import messages
from .models import Horario, Modalidade, Plano
from .forms import AgendamentoExperimentalForm

def home(request):
    planos = Plano.objects.filter(ativo=True)
    modalidades = Modalidade.objects.filter(ativa=True)
    modalidade_selecionada = request.GET.get('modalidade', '').strip()

    horarios = Horario.objects.select_related('modalidade').filter(
        ativo=True,
        modalidade__ativa=True,
    )
    if modalidade_selecionada:
        horarios = horarios.filter(modalidade__nome__iexact=modalidade_selecionada)

    ctx = {
        'nome_academia': 'IFITNESS',
        'descricao': 'Musculação, aulas coletivas e estrutura completa em ambiente climatizado para você treinar com conforto e foco em resultados.',
        'diferenciais': [
            'Equipamentos modernos para musculação e cardio',
            'Ambiente climatizado',
            'Avaliação física para acompanhar a sua evolução',
        ],
        'planos': planos,
        'modalidades': modalidades,
        'horarios': horarios,
        'modalidade_selecionada': modalidade_selecionada,
        'endereco': 'Rua Diácono Jair de Oliveira, 1005 - Santa Rosa CEP 13414-155 - Piracicaba - SP',
        'rede_social': '@IFITNESS',
    }
    return render(request, 'gym/home.html', ctx)


def cadastrar(request):
    return render(request, 'gym/cadastro.html')

def agendar_experimental(request):

    if request.method == 'POST':
        form = AgendamentoExperimentalForm(request.POST)

        if form.is_valid():
            form.save()

            messages.success(
                request,
                'Agendamento solicitado com sucesso!'
            )

            return redirect(request.path)

    else:
        form = AgendamentoExperimentalForm()

    return render(
        request,
        'gym/agendamento.html',
        {'form': form}
    )
