part of '../../app.dart';

extension _AccountAuthModule on _SomBomAppState {
  bool _validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
  Widget _login() => _scroll([
    Column(
      children: [
        SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [12.0, 24.0, 40.0, 28.0, 16.0]
                .map(
                  (height) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      width: 3,
                      height: height,
                      decoration: BoxDecoration(
                        color: Design.purple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        _gap(12),
        _text('SomBom', size: 32, weight: FontWeight.w800),
        _gap(12),
        _text('Mapeie o som da sua cidade', size: 16, color: Design.muted),
      ],
    ),
    _gap(32),
    _errorBox(),
    DemoField(
      label: 'E-mail',
      hint: 'seu@email.com',
      controller: loginEmail,
      email: true,
      labelSize: 14,
    ),
    _gap(16),
    DemoField(
      label: 'Senha',
      hint: '••••••••',
      controller: loginPassword,
      password: true,
      labelSize: 14,
      onSubmitted: (_) => _loginAction(),
    ),
    _gap(32),
    DemoButton('Entrar', onPressed: _loginAction),
    _gap(16),
    Center(
      child: TapTarget(
        label: 'Criar conta',
        onTap: () => _go(DemoScreen.register),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text.rich(
            TextSpan(
              style: Design.text(14, color: Design.muted),
              children: [
                const TextSpan(text: 'Não tem conta? '),
                TextSpan(
                  text: 'Criar conta',
                  style: Design.text(
                    14,
                    weight: FontWeight.w600,
                    color: Design.purple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ]);
  void _loginAction() {
    // Empty fields intentionally enter the synthetic demo without an account.
    if (loginEmail.text.isEmpty && loginPassword.text.isEmpty) {
      _enter();
      return;
    }
    if (!_validEmail(loginEmail.text) || loginPassword.text.isEmpty) {
      _update(
        () => _formError = 'Informe um e-mail válido e uma senha fictícia, ou deixe ambos vazios para explorar.',
      );
      return;
    }
    _enter();
  }

  Widget _register() => _scroll([
    _heading('Criar Conta'),
    _gap(24),
    _errorBox(),
    DemoField(label: 'Nome completo', hint: 'Seu Nome', controller: signName),
    _gap(14),
    DemoField(
      label: 'E-mail',
      hint: 'exemplo@sombom.com',
      controller: signEmail,
      email: true,
    ),
    _gap(14),
    DemoField(
      label: 'Senha',
      hint: 'Mínimo 8 caracteres',
      controller: signPassword,
      password: true,
    ),
    _gap(14),
    DemoField(
      label: 'Confirmar senha',
      hint: 'Repita a senha',
      controller: signConfirm,
      password: true,
    ),
    _gap(24),
    Row(
      children: [
        TapTarget(
          label: 'Aceitar termos de demonstração',
          selected: _terms,
          onTap: () => _update(() => _terms = !_terms),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _terms ? Design.purple : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Design.purple),
            ),
            child: _terms ? const FigmaAsset('f6f5a.svg', size: 12) : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TapTarget(
            label: 'Ver termos de privacidade',
            onTap: () => _message(
              'Privacidade nesta prévia',
              'Este é um cadastro simulado. Use informações fictícias. Não há criação de conta, envio de dados ou captura da sua localização.',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text('Li e aceito os Termos de Privacidade', size: 13),
                _gap(2),
                _text(
                  'Seus dados de geolocalização serão anônimos.',
                  size: 11,
                  color: Design.muted,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
    _gap(24),
    DemoButton(
      'Cadastrar',
      onPressed: () {
        String? error;
        if (signName.text.trim().isEmpty) {
          error = 'Informe um nome fictício para continuar.';
        } else if (!_validEmail(signEmail.text)) {
          error = 'Informe um e-mail fictício válido.';
        } else if (signPassword.text.length < 8) {
          error = 'A senha de teste precisa ter pelo menos 8 caracteres.';
        } else if (signConfirm.text != signPassword.text) {
          error = 'As senhas não coincidem.';
        } else if (!_terms) {
          error = 'Marque a opção de privacidade para testar o cadastro.';
        }
        if (error != null) {
          _update(() => _formError = error);
          return;
        }
        data.updateProfile(signName.text, data.bio, signEmail.text);
        _enter();
        _toast('Cadastro simulado. Nenhuma conta foi criada.');
      },
    ),
  ]);
  Future<void> _forgotPassword() async {
    final email = TextEditingController();
    String? error;
    await showDialog<void>(
      context: _ui,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Recuperar senha'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Use um e-mail fictício. Nenhuma mensagem será enviada.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'E-mail de teste',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (!_validEmail(email.text)) {
                  update(() => error = 'Informe um e-mail fictício válido.');
                  return;
                }
                final address = email.text.trim();
                Navigator.pop(context);
                _toast(
                  'Recuperação simulada para $address. Nenhum e-mail foi enviado.',
                );
              },
              child: const Text('Simular recuperação'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    email.dispose();
  }

  Widget _editProfile() => _scroll([
    _heading('Editar Perfil', trailing: 'Cancelar', onTrailing: _back),
    _gap(16),
    Center(
      child: TapTarget(
        label: 'Alterar avatar de demonstração',
        onTap: () => _update(() => _editAvatar = (_editAvatar + 1) % 3),
        child: Stack(
          children: [
            _avatar(80, fontSize: 24, avatar: _editAvatar),
            const Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.white,
                child: FigmaAsset('fae7b.svg', size: 14),
              ),
            ),
          ],
        ),
      ),
    ),
    _gap(16),
    _errorBox(),
    DemoField(
      label: 'Nome completo',
      hint: 'Rodrigo Mello',
      controller: editName,
    ),
    _gap(12),
    DemoField(
      label: 'Bio (multilinha)',
      hint: 'Monitorando ruído no bairro.',
      controller: editBio,
      multiline: true,
    ),
    _gap(12),
    DemoField(
      label: 'E-mail',
      hint: 'rodrigo@sombom.com',
      controller: editEmail,
      email: true,
    ),
    _gap(12),
    DemoField(
      label: 'Nova senha',
      hint: '••••••••',
      controller: editPassword,
      password: true,
    ),
    _gap(16),
    DemoButton(
      'Salvar',
      onPressed: () {
        if (editName.text.trim().isEmpty || !_validEmail(editEmail.text)) {
          _update(
            () => _formError = 'Preencha o nome e um e-mail de teste válido.',
          );
          return;
        }
        if (editPassword.text.isNotEmpty && editPassword.text.length < 8) {
          _update(
            () => _formError =
                'A senha de teste precisa ter pelo menos 8 caracteres.',
          );
          return;
        }
        data.updateProfile(editName.text, editBio.text, editEmail.text);
        data.setAvatar(_editAvatar);
        editPassword.clear();
        _back();
        _toast('Perfil de demonstração atualizado.');
      },
    ),
  ]);
  void _openEdit() {
    _editAvatar = data.avatar;
    editName.text = data.name;
    editBio.text = data.bio;
    editEmail.text = data.email;
    editPassword.clear();
    _go(DemoScreen.editProfile);
  }

  Widget _settings() => _scroll([
    Row(
      children: [
        Expanded(child: _text('Ajustes', size: 22, weight: FontWeight.w800)),
        TapTarget(
          label: 'Voltar ao perfil',
          onTap: _back,
          child: const Icon(CupertinoIcons.xmark, size: 18),
        ),
      ],
    ),
    _gap(18),
    _text('CONTA', size: 13, weight: FontWeight.w600, color: Design.muted),
    _gap(12),
    DemoCard(
      radius: 12,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _settingRow('Dados pessoais', _openEdit),
          const Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: Design.border,
          ),
          _settingRow(
            'Segurança',
            () => _message(
              'Segurança',
              'Esta prévia não usa autenticação. Não informe senhas reais; todos os campos servem apenas para testar o fluxo.',
            ),
          ),
        ],
      ),
    ),
    _gap(18),
    _text('APARÊNCIA', size: 13, weight: FontWeight.w600, color: Design.muted),
    _gap(12),
    DemoCard(
      radius: 12,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _text('Tema visual'),
          _gap(8),
          DemoSegments(
            labels: const ['Sistema', 'Claro', 'Escuro'],
            selected: data.theme,
            onChanged: data.setTheme,
          ),
        ],
      ),
    ),
    _gap(18),
    _text(
      'PRIVACIDADE',
      size: 13,
      weight: FontWeight.w600,
      color: Design.muted,
    ),
    _gap(12),
    DemoCard(
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _text('Anonimato total dos relatos', size: 13)),
          CupertinoSwitch(
            value: data.anonymous,
            activeTrackColor: Design.green,
            onChanged: data.setAnonymous,
          ),
        ],
      ),
    ),
    _gap(18),
    DemoButton(
      'Sair da Conta',
      destructive: true,
      onPressed: () {
        _stopDemo();
        editPassword.clear();
        loginEmail.clear();
        loginPassword.clear();
        _update(
          () => _history
            ..clear()
            ..add(DemoScreen.login),
        );
      },
    ),
  ]);
  Widget _settingRow(String title, VoidCallback onTap) => TapTarget(
    label: title,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _text(title, size: 16)),

          const Icon(
            CupertinoIcons.chevron_right,
            color: Design.muted,
            size: 16,
          ),
        ],
      ),
    ),
  );
}
