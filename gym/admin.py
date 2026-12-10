from django.contrib import admin
from .models import Horario, Modalidade, Plano
from .models import AgendamentoExperimental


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