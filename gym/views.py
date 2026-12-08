from django.shortcuts import render

# Create your views here.

def home(request):
    ctx = {
        'nome_academia': 'IFITNESS',
        'descricao': 'Musculação, aulas coletivas e estrutura completa em ambiente climatizado para você treinar com conforto e foco em resultados.',
        'diferenciais': [
            'Equipamentos modernos para musculação e cardio',
            'Ambiente climatizado',
            'Avaliação física para acompanhar a sua evolução'
        ],
        'endereco': 'Rua Diácono Jair de Oliveira, 1005 - Santa Rosa CEP 13414-155 - Piracicaba - SP',
        'rede_social': '@IFITNESS',
    }
    return render(request, 'gym/home.html', ctx)

def cadastrar(request):
    return render(request, 'gym/cadastro.html')