import re
from django import forms
from .models import AgendamentoExperimental, Modalidade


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