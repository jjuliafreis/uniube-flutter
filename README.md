# Minhas Tarefas

Aplicativo de lista de tarefas por dia, desenvolvido em Flutter. A pessoa se
cadastra, entra na conta, escolhe um dia no calendário e organiza as tarefas
daquele dia: adicionar, editar, remover e marcar como concluída.

## Telas

1. **Login**: email e senha num cartão central, com atalho para criar conta.
2. **Cadastro**: nome, email, RA e senha, com entrada automática ao concluir.
3. **Início**: saudação na barra do topo e o calendário do mês. Ao tocar em um
   dia, abre a tela de tarefas daquele dia.
4. **Tarefas do dia**: lista do dia escolhido. A nova tarefa entra por um painel
   que sobe na parte de baixo da tela.

## Regras de funcionamento

- Toda tarefa nova nasce como pendente.
- As tarefas pertencem ao dia escolhido no calendário.
- A lista mostra primeiro as pendentes e depois as concluídas, e dentro de cada
  grupo a ordem é alfabética.
- O login e as tarefas ficam salvos no próprio aparelho com shared_preferences,
  então continuam disponíveis depois de fechar e abrir o app.

## Identidade visual

A paleta principal é o rosa. O login fica num cartão branco centralizado sobre o
fundo rosa e as telas usam uma barra de aplicativo no topo, com botões em formato
de pílula, um calendário de células quadradas e ícones de tema leve e floral.

## Estrutura do código

```
lib/
  main.dart                  ponto de entrada e tema do app
  theme.dart                 cores e estilo dos componentes
  app_info.dart              assinatura do app
  models/task.dart           modelo de uma tarefa
  services/store.dart        estado e persistência local (contas e tarefas)
  widgets/
    auth_shell.dart          cartão central das telas de login e cadastro
    month_calendar.dart      calendário mensal próprio
    task_tile.dart           item da lista de tarefas
    watermark.dart           assinatura no rodapé
  screens/
    login_screen.dart        tela de login
    register_screen.dart     tela de cadastro
    home_screen.dart         saudação e calendário do mês
    day_tasks_screen.dart    tarefas do dia escolhido
```

O estado fica num `ChangeNotifier` único e as telas reagem a ele, então
adicionar, editar, remover ou concluir uma tarefa atualiza a interface na hora.

## Como rodar

Pré requisitos: Flutter instalado e, para rodar como app de desktop no Linux,
os pacotes de build do sistema:

```
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev
```

Como o repositório guarda apenas o código Dart, gere as pastas de plataforma
uma vez e rode. Dentro da pasta do projeto:

```
mv lib lib_bak && mv pubspec.yaml pubspec_bak.yaml
flutter create . --project-name julia_tarefas --org br.com.julia --platforms=linux
rm -rf lib pubspec.yaml
mv lib_bak lib && mv pubspec_bak.yaml pubspec.yaml
flutter pub get
flutter run -d linux
```

## Feito por Júlia
