import re
from django import forms
from django.contrib.auth.forms import UserCreationForm
from django.contrib.auth.models import User
from .models import AgendamentoExperimental, Modalidade, Aluno


class AgendamentoExperimentalForm(forms.ModelForm):

    class Meta:
        model = AgendamentoExperimental

        fields = [
            'nome',
            'whatsapp',
            'modalidade',
            'turno',
        ]

        labels = {
            'nome': 'Nome completo',
            'whatsapp': 'WhatsApp',
            'modalidade': 'Modalidade',
            'turno': 'Turno',
        }

        widgets = {
            'nome': forms.TextInput(attrs={
                'placeholder': 'Digite seu nome',
            }),
            'whatsapp': forms.TextInput(attrs={
                'placeholder': '(19) 99999-9999',
                'type': 'tel',
            }),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)

        self.fields['modalidade'].queryset = (
            Modalidade.objects.filter(ativa=True)
        )

        self.fields['modalidade'].empty_label = (
            'Selecione uma modalidade'
        )

    def clean_nome(self):
        nome = self.cleaned_data['nome'].strip()

        if len(nome) < 3:
            raise forms.ValidationError(
                'Informe um nome válido.'
            )

        return nome

    def clean_whatsapp(self):
        whatsapp = self.cleaned_data['whatsapp']

        if not re.fullmatch(r'[0-9()\s-]+', whatsapp):
            raise forms.ValidationError(
                'Informe um WhatsApp válido.'
            )

        whatsapp = re.sub(r'\D', '', whatsapp)

        if len(whatsapp) not in (10, 11):
            raise forms.ValidationError(
                'Informe o WhatsApp com DDD.'
            )

        return whatsapp

class CadastroAlunoForm(UserCreationForm):
    nome = forms.CharField(
        label='Nome completo',
        max_length=120,
        widget=forms.TextInput(attrs={'placeholder': 'Digite seu nome completo'}),
    )
    email = forms.EmailField(
        label='E-mail',
        required=True,
        widget=forms.EmailInput(attrs={'placeholder': 'seu@email.com'}),
    )
    cpf = forms.CharField(
        label='CPF',
        max_length=14,
        widget=forms.TextInput(attrs={'placeholder': '000.000.000-00'}),
    )
    telefone = forms.CharField(
        label='Telefone / WhatsApp',
        max_length=20,
        widget=forms.TextInput(attrs={'placeholder': '(19) 99999-9999', 'type': 'tel'}),
    )
    data_nascimento = forms.DateField(
        label='Data de nascimento',
        required=False,
        widget=forms.DateInput(attrs={'type': 'date'}),
    )

    class Meta:
        model = User
        fields = (
            'username',
            'email',
            'nome',
            'cpf',
            'telefone',
            'data_nascimento',
            'password1',
            'password2',
        )
        labels = {
            'username': 'Usuário para login',
        }

    def clean_cpf(self):
        cpf = re.sub(r'\D', '', self.cleaned_data['cpf'])
        if len(cpf) != 11:
            raise forms.ValidationError('Informe um CPF válido com 11 dígitos.')
        if Aluno.objects.filter(cpf=cpf).exists():
            raise forms.ValidationError('Já existe um aluno cadastrado com este CPF.')
        return cpf

    def clean_telefone(self):
        telefone = re.sub(r'\D', '', self.cleaned_data['telefone'])
        if len(telefone) not in (10, 11):
            raise forms.ValidationError('Informe um telefone válido com DDD.')
        return telefone

    def save(self, commit=True):
        user = super().save(commit=False)
        user.email = self.cleaned_data['email']
        if commit:
            user.save()
            Aluno.objects.create(
                usuario=user,
                nome=self.cleaned_data['nome'].strip(),
                cpf=self.cleaned_data['cpf'],
                telefone=self.cleaned_data['telefone'],
                data_nascimento=self.cleaned_data.get('data_nascimento'),
            )
        return user