from django.db import models
from django.contrib.auth.models import User

class Plano(models.Model):
    
    nome = models.CharField(max_length=120, unique=True)
    valor_mensal = models.DecimalField(max_digits=8, decimal_places=2)
    fidelidade_meses = models.PositiveIntegerField(default=0)
    convidados_mes = models.PositiveIntegerField(default=0)
    beneficios = models.CharField(max_length=360)
    ativo = models.BooleanField(default=True)

    class Meta:
        ordering = ['valor_mensal']
        verbose_name = 'Plano'
        verbose_name_plural = 'Planos'

    def __str__(self):
        return f'{self.nome} - R$ {self.valor_mensal:.2f}'

    @property
    def fidelidade_texto(self):
        if self.fidelidade_meses == 0:
            return 'Sem fidelidade'
        if self.fidelidade_meses == 1:
            return '1 mês'
        return f'{self.fidelidade_meses} meses'


class Modalidade(models.Model):
    

    nome = models.CharField(max_length=120, unique=True)
    descricao = models.CharField(max_length=255)
    ativa = models.BooleanField(default=True)

    class Meta:
        ordering = ['nome']
        verbose_name = 'Modalidade'
        verbose_name_plural = 'Modalidades'

    def __str__(self):
        return self.nome


class Horario(models.Model):

    PERIODO_SEG_SEX = 'seg_sex'
    PERIODO_SAB_FERIADOS = 'sab_feriados'
    PERIODO_SEG_QUA_SEX = 'seg_qua_sex'
    PERIODO_TER_QUI = 'ter_qui'
    PERIODO_SABADO = 'sabado'

    DIAS_CHOICES = [
        (PERIODO_SEG_SEX, 'Segunda a Sexta'),
        (PERIODO_SAB_FERIADOS, 'Sábados e Feriados'),
        (PERIODO_SEG_QUA_SEX, 'Segunda, Quarta e Sexta'),
        (PERIODO_TER_QUI, 'Terça e Quinta'),
        (PERIODO_SABADO, 'Sábado'),
    ]

    modalidade = models.ForeignKey(
        Modalidade,
        on_delete=models.CASCADE,
        related_name='horarios',
    )
    dias = models.CharField(max_length=20, choices=DIAS_CHOICES)
    hora_inicio = models.TimeField()
    hora_fim = models.TimeField()
    vagas_maximas = models.PositiveIntegerField(null=True, blank=True)
    ativo = models.BooleanField(default=True)

    class Meta:
        ordering = ['modalidade__nome', 'dias', 'hora_inicio']
        verbose_name = 'Horário'
        verbose_name_plural = 'Horários'

    def __str__(self):
        inicio = self.hora_inicio.strftime('%H:%M')
        fim = self.hora_fim.strftime('%H:%M')
        return f'{self.modalidade.nome} ({self.get_dias_display()}: {inicio} - {fim})'

class AgendamentoExperimental(models.Model):

    TURNO_CHOICES = [
        ('manha', 'Manhã'),
        ('tarde', 'Tarde'),
        ('noite', 'Noite'),
    ]

    STATUS_CHOICES = [
        ('pendente', 'Esperando confirmação'),
        ('confirmado', 'Agendamento confirmado'),
        ('cancelado', 'Cancelado'),
    ]

    nome = models.CharField(max_length=120)
    whatsapp = models.CharField(max_length=20)

    modalidade = models.ForeignKey(
        Modalidade,
        on_delete=models.CASCADE,
        related_name='agendamentos',
    )

    turno = models.CharField(
        max_length=10,
        choices=TURNO_CHOICES,
    )

    status = models.CharField(
        max_length=20,
        choices=STATUS_CHOICES,
        default='pendente',
    )

    criado_em = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-criado_em']
        verbose_name = 'Agendamento Experimental'
        verbose_name_plural = 'Agendamentos Experimentais'

    def __str__(self):
        return f'{self.nome} - {self.modalidade.nome}'

class Aluno(models.Model):
    usuario = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name='aluno',
    )
    nome = models.CharField(max_length=120)
    cpf = models.CharField(max_length=11, unique=True)
    telefone = models.CharField(max_length=20)
    data_nascimento = models.DateField(null=True, blank=True)
    criado_em = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['nome']
        verbose_name = 'Aluno'
        verbose_name_plural = 'Alunos'

    def __str__(self):
        return self.nome


class Matricula(models.Model):
    STATUS_CHOICES = [
        ('ativa', 'Ativa'),
        ('suspensa', 'Suspensa'),
        ('cancelada', 'Cancelada'),
        ('encerrada', 'Encerrada'),
    ]

    aluno = models.ForeignKey(
        Aluno,
        on_delete=models.CASCADE,
        related_name='matriculas',
    )
    plano = models.ForeignKey(
        Plano,
        on_delete=models.PROTECT,
        related_name='matriculas',
    )
    data_inicio = models.DateField(auto_now_add=True)
    data_fim = models.DateField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=STATUS_CHOICES,
        default='ativa',
    )

    class Meta:
        ordering = ['-data_inicio']
        verbose_name = 'Matrícula'
        verbose_name_plural = 'Matrículas'

    def __str__(self):
        return f'{self.aluno.nome} - {self.plano.nome} ({self.get_status_display()})'


class Exercicio(models.Model):
    nome = models.CharField(max_length=120, unique=True)
    grupo_muscular = models.CharField(max_length=80)

    class Meta:
        ordering = ['grupo_muscular', 'nome']
        verbose_name = 'Exercício'
        verbose_name_plural = 'Exercícios'

    def __str__(self):
        return f'{self.nome} ({self.grupo_muscular})'


class FichaTreino(models.Model):
    aluno = models.ForeignKey(
        Aluno,
        on_delete=models.CASCADE,
        related_name='fichas_treino',
    )
    titulo = models.CharField(max_length=120)
    objetivo = models.CharField(max_length=200, blank=True)
    ativa = models.BooleanField(default=True)
    criada_em = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-criada_em']
        verbose_name = 'Ficha de Treino'
        verbose_name_plural = 'Fichas de Treino'

    def __str__(self):
        return f'{self.titulo} - {self.aluno.nome}'


class ItemFichaTreino(models.Model):
    ficha = models.ForeignKey(
        FichaTreino,
        on_delete=models.CASCADE,
        related_name='itens',
    )
    exercicio = models.ForeignKey(
        Exercicio,
        on_delete=models.PROTECT,
        related_name='itens_ficha',
    )
    series = models.PositiveIntegerField()
    repeticoes = models.CharField(max_length=30)
    descanso_segundos = models.PositiveIntegerField(default=60)
    observacao = models.CharField(max_length=200, blank=True)

    class Meta:
        verbose_name = 'Item da Ficha'
        verbose_name_plural = 'Itens da Ficha'

    def __str__(self):
        return f'{self.exercicio.nome} ({self.series}x{self.repeticoes})'


class Depoimento(models.Model):
    aluno = models.ForeignKey(
        Aluno,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='depoimentos',
    )
    nome_exibicao = models.CharField(max_length=80)
    texto = models.TextField(max_length=400)
    nota = models.PositiveSmallIntegerField(default=5)
    aprovado = models.BooleanField(default=False)
    criado_em = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-criado_em']
        verbose_name = 'Depoimento'
        verbose_name_plural = 'Depoimentos'

    def __str__(self):
        return f'{self.nome_exibicao} ({self.nota}/5)'