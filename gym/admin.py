from django.contrib import admin
from .models import (
    AgendamentoExperimental,
    Aluno,
    Depoimento,
    Exercicio,
    FichaTreino,
    Horario,
    ItemFichaTreino,
    Matricula,
    Modalidade,
    Plano,
)


@admin.register(Plano)
class PlanoAdmin(admin.ModelAdmin):
    list_display = ('nome', 'valor_mensal', 'fidelidade_meses', 'convidados_mes', 'ativo')
    list_filter = ('ativo', 'fidelidade_meses')
    search_fields = ('nome', 'beneficios')
    list_editable = ('ativo',)


@admin.register(Modalidade)
class ModalidadeAdmin(admin.ModelAdmin):
    list_display = ('nome', 'descricao', 'ativa')
    list_filter = ('ativa',)
    search_fields = ('nome', 'descricao')
    list_editable = ('ativa',)


@admin.register(Horario)
class HorarioAdmin(admin.ModelAdmin):
    list_display = ('modalidade', 'dias', 'hora_inicio', 'hora_fim', 'vagas_maximas', 'ativo')
    list_filter = ('modalidade', 'dias', 'ativo')
    search_fields = ('modalidade__nome',)
    list_editable = ('ativo',)

@admin.register(AgendamentoExperimental)
class AgendamentoExperimentalAdmin(admin.ModelAdmin):
    list_display = (
        'nome',
        'whatsapp',
        'modalidade',
        'turno',
        'status',
        'criado_em',
    )

    list_filter = ('status', 'turno', 'modalidade')

    search_fields = ('nome', 'whatsapp')

    list_editable = ('status',)

    readonly_fields = ('criado_em',)

@admin.register(Aluno)
class AlunoAdmin(admin.ModelAdmin):
    list_display = ('nome', 'cpf', 'telefone', 'usuario', 'criado_em')
    search_fields = ('nome', 'cpf', 'usuario__username', 'usuario__email')
    readonly_fields = ('criado_em',)


@admin.register(Matricula)
class MatriculaAdmin(admin.ModelAdmin):
    list_display = ('aluno', 'plano', 'status', 'data_inicio', 'data_fim')
    list_filter = ('status', 'plano')
    search_fields = ('aluno__nome', 'aluno__cpf')
    list_editable = ('status',)


@admin.register(Exercicio)
class ExercicioAdmin(admin.ModelAdmin):
    list_display = ('nome', 'grupo_muscular')
    list_filter = ('grupo_muscular',)
    search_fields = ('nome', 'grupo_muscular')


class ItemFichaTreinoInline(admin.TabularInline):
    model = ItemFichaTreino
    extra = 1


@admin.register(FichaTreino)
class FichaTreinoAdmin(admin.ModelAdmin):
    list_display = ('titulo', 'aluno', 'objetivo', 'ativa', 'criada_em')
    list_filter = ('ativa',)
    search_fields = ('titulo', 'aluno__nome')
    list_editable = ('ativa',)
    inlines = [ItemFichaTreinoInline]


@admin.register(Depoimento)
class DepoimentoAdmin(admin.ModelAdmin):
    list_display = ('nome_exibicao', 'nota', 'aprovado', 'criado_em')
    list_filter = ('aprovado', 'nota')
    search_fields = ('nome_exibicao', 'texto')
    list_editable = ('aprovado',)
    readonly_fields = ('criado_em',)