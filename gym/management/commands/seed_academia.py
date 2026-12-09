from datetime import time
from django.core.management.base import BaseCommand
from gym.models import Horario, Modalidade, Plano


class Command(BaseCommand):
    help = 'Popula os planos, modalidades e horários iniciais da IFITNESS.'

    def handle(self, *args, **options):
        planos_iniciais = [
            {
                'nome': 'Plano Smart',
                'valor_mensal': 99.90,
                'fidelidade_meses': 0,
                'convidados_mes': 1,
                'beneficios': 'Musculação livre em qualquer horário',
            },
            {
                'nome': 'Plano Iron',
                'valor_mensal': 149.90,
                'fidelidade_meses': 6,
                'convidados_mes': 3,
                'beneficios': 'Musculação + coletivas + avaliação trimestral',
            },
            {
                'nome': 'Plano VIP Black',
                'valor_mensal': 229.90,
                'fidelidade_meses': 12,
                'convidados_mes': 5,
                'beneficios': 'Tudo do Iron + 5 convidados/mês + camiseta',
            },
        ]

        for dados in planos_iniciais:
            Plano.objects.update_or_create(
                nome=dados['nome'],
                defaults=dados,
            )

        modalidades_iniciais = [
            ('Musculação', 'Treinamento resistido com pesos livres e máquinas em ambiente climatizado.'),
            ('Spinning', 'Aula coletiva de ciclismo indoor de alta queima calórica.'),
            ('FitDance', 'Aula coletiva de dança com coreografias dinâmicas e divertidas.'),
            ('CrossTraining', 'Treinamento funcional de alta intensidade para força e condicionamento.'),
            ('Muay Thai', 'Arte marcial focada em condicionamento físico, técnica e defesa pessoal.'),
        ]

        modalidades_map = {}
        for nome, descricao in modalidades_iniciais:
            modalidade, _ = Modalidade.objects.update_or_create(
                nome=nome,
                defaults={'descricao': descricao, 'ativa': True},
            )
            modalidades_map[nome] = modalidade

        horarios_iniciais = [
            ('Musculação', Horario.PERIODO_SEG_SEX, time(5, 0), time(23, 0), None),
            ('Musculação', Horario.PERIODO_SAB_FERIADOS, time(8, 0), time(16, 0), None),
            ('Spinning', Horario.PERIODO_SEG_QUA_SEX, time(7, 0), time(8, 0), 20),
            ('Spinning', Horario.PERIODO_TER_QUI, time(19, 0), time(20, 0), 20),
            ('FitDance', Horario.PERIODO_SEG_QUA_SEX, time(18, 0), time(19, 0), 25),
            ('CrossTraining', Horario.PERIODO_SEG_SEX, time(19, 0), time(20, 0), 20),
            ('Muay Thai', Horario.PERIODO_TER_QUI, time(20, 0), time(21, 0), 20),
            ('Muay Thai', Horario.PERIODO_SABADO, time(10, 0), time(11, 30), 20),
        ]

        for nome_mod, dias, inicio, fim, vagas in horarios_iniciais:
            Horario.objects.update_or_create(
                modalidade=modalidades_map[nome_mod],
                dias=dias,
                hora_inicio=inicio,
                hora_fim=fim,
                defaults={'vagas_maximas': vagas, 'ativo': True},
            )

        self.stdout.write(self.style.SUCCESS('Planos, modalidades e horários populados com sucesso!'))
