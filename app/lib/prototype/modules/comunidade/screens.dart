part of '../../app.dart';

extension _CommunityModule on _SomBomAppState {
  Widget _feed() {
    final reports = data.allReports
        .where(
          (r) =>
              _feedFilter == 0 ||
              _feedFilter == 1 && data.watchedRegions.contains(r.regionId) ||
              _feedFilter == 2 && r.owned,
        )
        .toList();
    return _scroll([
      Row(
        children: [
          Expanded(
            child: _text('SomBom Feed', size: 22, weight: FontWeight.w800),
          ),
          TapTarget(
            label: 'Abrir mapa de ruído',
            onTap: () => _go(DemoScreen.map),
            child: const FigmaAsset('21fb6.svg', size: 24),
          ),
        ],
      ),
      _gap(8),
      _text(
        'Sua cidade em uma demonstração interativa',
        size: 12,
        color: Design.muted,
      ),
      _gap(16),
      _text(
        'Zonas Ativas Próximas',
        weight: FontWeight.w600,
        color: Design.muted,
      ),
      _gap(8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: DemoState.regions.take(5).map((r) {
            final records = data.filtered(period: 4, regionId: r.id);
            final average = DemoState.energyAverage(
              records.map((p) => p.level),
            );
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TapTarget(
                label: 'Ver zona ${r.name}',
                onTap: () => _openMap(r.id),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Design.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: noiseColor(average),
                          width: 3,
                        ),
                      ),
                      child: const Center(
                        child: FigmaAsset('82663.svg', size: 24),
                      ),
                    ),
                    _gap(4),
                    _text(r.name, size: 11),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
      _gap(16),
      DemoSegments(
        labels: const ['Recentes', 'Acompanhando', 'Meus relatos'],
        selected: _feedFilter,
        onChanged: (i) => _update(() => _feedFilter = i),
      ),
      _gap(16),
      if (data.storageError) ...[
        DemoCard(
          child: _text(
            'Não foi possível salvar a demonstração. Você pode continuar nesta sessão.',
            size: 12,
            color: Design.red,
          ),
        ),
        _gap(12),
      ],
      if (reports.isEmpty)
        _emptyState(
          _feedFilter == 2
              ? 'Você ainda não registrou um incômodo'
              : 'Nenhuma região acompanhada',
          'Explore o mapa ou crie seu primeiro relato fictício.',
          action: 'Abrir mapa',
          onAction: () => _go(DemoScreen.map),
        ),
      ...reports.map(
        (r) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _reportCard(r),
        ),
      ),
    ]);
  }

  Widget _reportCard(DemoReport r) => DemoCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TapTarget(
          label: 'Abrir relato ${r.displayTitle}',
          onTap: () => _openReport(r),
          child: Row(
            children: [
              _avatar(
                40,
                initials: r.owned ? (r.anonymous ? 'SB' : data.initials) : 'SB',
                fontSize: 14,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _text(r.displayTitle, weight: FontWeight.w600),
                    _gap(3),
                    _text(
                      '${_date(r.when)} · ${DemoState.region(r.regionId).name}',
                      size: 11,
                      color: Design.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DbBadge('${r.level} dB', color: noiseColor(r.level)),
            ],
          ),
        ),
        _gap(12),
        if (r.note.isNotEmpty) ...[
          TapTarget(
            label: 'Ver detalhes do relato ${r.id}',
            onTap: () => _openReport(r),
            child: _text(r.note, height: 1.3),
          ),
          _gap(12),
        ],
        TapTarget(
          label: 'Abrir mapa do relato ${r.id}',
          onTap: () => _openMap(r.regionId),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 110,
              child: IgnorePointer(
                child: MockNoiseMap(
                  reports: data.filtered(regionId: r.regionId),
                  focusRegionId: r.regionId,
                  onRegionTap: (_) {},
                  interactive: false,
                ),
              ),
            ),
          ),
        ),
        _gap(12),
        Row(
          children: [
            _postAction(
              'Curtir relato ${r.id}',
              '00fac.svg',
              '${data.likesFor(r.id)}',
              () => data.toggleLike(r.id),
              active: data.likes.contains(r.id),
            ),
            const SizedBox(width: 20),
            _postAction(
              'Ver comentários ${r.id}',
              '2c99c.svg',
              '${data.commentsFor(r.id).length}',
              () => _openReport(r),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _postAction(
                'Partilhar relato ${r.id}',
                '033ec.svg',
                'Partilhar',
                () => _shareReport(r),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _postAction(
    String label,
    String asset,
    String text,
    VoidCallback action, {
    bool active = false,
  }) => TapTarget(
    label: label,
    selected: active,
    onTap: action,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FigmaAsset(asset, size: 20, color: active ? Design.magenta : null),
        const SizedBox(width: 6),
        _text(text, size: 12, color: active ? Design.magenta : Design.muted),
      ],
    ),
  );
  Future<void> _shareReport(DemoReport r) => showDialog<void>(
    context: _ui,
    builder: (context) => AlertDialog(
      title: const Text('Prévia de compartilhamento'),
      content: Text(
        '${r.displayTitle}\n${r.level} dB simulados · ${DemoState.region(r.regionId).name}\n\n${r.note}\n\nNada será publicado ou enviado.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            _toast('Compartilhamento concluído na demonstração.');
          },
          child: const Text('Simular compartilhamento'),
        ),
      ],
    ),
  );
  Widget _search() {
    final query = search.text.trim().toLowerCase();
    final regions = DemoState.regions.where((r) {
      final records = data.filtered(regionId: r.id);
      final average = DemoState.energyAverage(records.map((p) => p.level));
      return (query.isEmpty || r.name.toLowerCase().contains(query)) &&
          (_searchLevel == 0 ||
              _searchLevel == 1 && average < 50 ||
              _searchLevel == 2 && average >= 50 && average <= 70 ||
              _searchLevel == 3 && average > 70);
    }).toList();
    return _scroll([
      DemoCard(
        radius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const FigmaAsset('00f65.svg', size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: search,
                onChanged: (_) => _update(() {}),
                style: Design.text(15),
                decoration: InputDecoration(
                  hintText: 'Buscar região ou bairro',
                  hintStyle: Design.text(15, color: Design.muted),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (query.isNotEmpty)
              IconButton(
                tooltip: 'Limpar busca',
                onPressed: () {
                  search.clear();
                  _update(() {});
                },
                icon: const Icon(
                  CupertinoIcons.xmark_circle_fill,
                  size: 18,
                  color: Design.muted,
                ),
              ),
          ],
        ),
      ),
      _gap(16),
      _text('Zonas populares', weight: FontWeight.w600, color: Design.muted),
      _gap(8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: ['Copacabana', 'Ipanema', 'Centro', 'Savassi']
            .map(
              (name) => ActionChip(
                label: Text(name, style: Design.text(12)),
                onPressed: () {
                  search.text = name;
                  _update(() {});
                },
              ),
            )
            .toList(),
      ),
      _gap(16),
      _text('Nível de ruído', weight: FontWeight.w600, color: Design.muted),
      _gap(8),
      DemoSegments(
        labels: const ['Todos', 'Silêncio', 'Moderado', 'Alto'],
        selected: _searchLevel,
        onChanged: (i) => _update(() => _searchLevel = i),
      ),
      _gap(16),
      _text(
        '${regions.length} região(ões) encontrada(s)',
        weight: FontWeight.w600,
        color: Design.muted,
      ),
      _gap(10),
      if (regions.isEmpty)
        _emptyState(
          'Nenhuma região encontrada',
          'Tente outro nome ou remova o filtro de intensidade.',
          action: 'Limpar busca e filtros',
          onAction: () {
            search.clear();
            _update(() => _searchLevel = 0);
          },
        ),
      ...regions.map((r) {
        final records = data.filtered(regionId: r.id);
        final avg = DemoState.energyAverage(records.map((p) => p.level))
            .round();
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TapTarget(
            label: 'Ver região ${r.name}',
            onTap: () => _openMap(r.id),
            child: DemoCard(
              radius: 12,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _text(r.name, size: 15, weight: FontWeight.w600),
                        _gap(3),
                        _text(
                          '${records.length} relato(s) · ${DemoState.classification(avg)}',
                          size: 11,
                          color: Design.muted,
                        ),
                      ],
                    ),
                  ),
                  DbBadge('$avg dB', color: noiseColor(avg)),
                ],
              ),
            ),
          ),
        );
      }),
    ]);
  }

  Widget _detail() {
    final report = data.report(_selectedReportId);
    if (report == null) {
      return _scroll([
        _heading('Relato indisponível'),
        _gap(16),
        _emptyState(
          'Este relato foi excluído',
          'Os demais registros continuam no feed.',
          action: 'Voltar',
          onAction: _back,
        ),
      ]);
    }
    final comments = data.commentsFor(report.id);
    final linked = data.measurements
        .where((m) => m.id == report.measurementId)
        .firstOrNull;
    return _scroll([
      Row(
        children: [
          Expanded(child: _heading('Detalhes do Relato')),
          if (report.owned)
            IconButton(
              tooltip: 'Excluir meu relato',
              onPressed: () => _deleteReport(report),
              icon: const Icon(
                CupertinoIcons.trash,
                size: 20,
                color: Design.red,
              ),
            ),
        ],
      ),
      _gap(16),
      TapTarget(
        label: 'Ver região do relato no mapa',
        onTap: () => _openMap(report.regionId),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 160,
            child: IgnorePointer(
              child: MockNoiseMap(
                reports: data.filtered(regionId: report.regionId),
                focusRegionId: report.regionId,
                onRegionTap: (_) {},
                interactive: false,
              ),
            ),
          ),
        ),
      ),
      _gap(16),
      DemoCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _text('Intensidade simulada', size: 13, color: Design.muted),
                  _gap(4),
                  _text(
                    '${report.level} dB',
                    size: 36,
                    weight: FontWeight.w800,
                    color: noiseColor(report.level),
                  ),
                ],
              ),
            ),
            DbBadge(
              DemoState.classification(report.level).toUpperCase(),
              color: noiseColor(report.level),
            ),
          ],
        ),
      ),
      _gap(16),
      if (linked != null) ...[
        DemoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _text(
                'Medição vinculada · ${_duration(linked.seconds)}',
                size: 12,
                weight: FontWeight.w600,
              ),
              _gap(12),
              _measurementStats(linked.samples),
              _gap(8),
              NoiseChart(samples: linked.samples),
            ],
          ),
        ),
        _gap(16),
      ],
      _text(report.displayTitle, size: 17, weight: FontWeight.w700),
      _gap(8),
      _text(
        '${_date(report.when)} · ${DemoState.region(report.regionId).name}',
        size: 12,
        color: Design.muted,
      ),
      _gap(6),
      _text(
        '${report.anonymous ? 'Anônimo' : report.author} · ${report.intensity}',
        size: 12,
        color: Design.muted,
      ),
      _gap(12),
      _text(
        report.note.isEmpty
            ? 'Registro de incômodo ${report.intensity.toLowerCase()}.'
            : report.note,
        height: 1.4,
      ),
      _gap(16),
      Row(
        children: [
          _postAction(
            'Curtir este relato',
            '00fac.svg',
            '${data.likesFor(report.id)}',
            () => data.toggleLike(report.id),
            active: data.likes.contains(report.id),
          ),
          const SizedBox(width: 24),
          _postAction(
            'Partilhar este relato',
            '033ec.svg',
            'Partilhar',
            () => _shareReport(report),
          ),
        ],
      ),
      _gap(20),
      _text(
        'Comentários (${comments.length})',
        weight: FontWeight.w600,
        color: Design.muted,
      ),
      _gap(12),
      if (comments.isEmpty)
        _text(
          'Seja a primeira pessoa a comentar nesta demonstração.',
          size: 13,
          color: Design.muted,
        ),
      ...comments.map(
        (c) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _commentCard(c.author, c.text),
        ),
      ),
    ]);
  }

  Widget _commentCard(String name, String text) => DemoCard(
    radius: 12,
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Design.purple,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            _text(name, size: 13, weight: FontWeight.w600),
          ],
        ),
        _gap(8),
        _text(text, size: 13),
      ],
    ),
  );
  Widget _commentBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: DemoCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: comment,
              maxLength: 500,
              onSubmitted: (_) => _sendComment(),
              style: Design.text(14),
              decoration: InputDecoration(
                hintText: 'Adicionar um comentário...',
                hintStyle: Design.text(14, color: Design.muted),
                counterText: '',
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Enviar comentário',
            onPressed: data.report(_selectedReportId) == null
                ? null
                : _sendComment,
            icon: const FigmaAsset('63955.svg', size: 20),
          ),
        ],
      ),
    ),
  );
  void _sendComment() {
    if (comment.text.trim().isEmpty) {
      _toast('Escreva um comentário para continuar.');
      return;
    }
    data.addComment(comment.text, reportId: _selectedReportId);
    comment.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    _toast('Comentário adicionado ao relato.');
  }

  Future<void> _deleteReport(DemoReport report) async {
    final confirmed = await showDialog<bool>(
      context: _ui,
      builder: (context) => AlertDialog(
        title: const Text('Excluir este relato?'),
        content: const Text(
          'Ele será removido do feed, do perfil e do mapa desta demonstração.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    data.deleteReport(report.id);
    _back();
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Relato excluído.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => data.restoreReport(report),
          ),
        ),
      );
  }

  Widget _notifications() => _scroll([
    Row(
      children: [
        Expanded(
          child: _text('Notificações', size: 22, weight: FontWeight.w800),
        ),
        TextButton(
          onPressed: () {
            for (var i = 0; i < 4; i++) {
              data.markRead(i);
            }
          },
          child: const Text('Ler todas'),
        ),
      ],
    ),
    _gap(8),
    _text(
      '${4 - data.readNotifications.length} não lida(s)',
      size: 12,
      color: Design.muted,
    ),
    _gap(16),
    ...List.generate(4, (i) {
      const titles = [
        'Maria curtiu seu registro',
        'João começou a te seguir',
        'Zona barulhenta próxima',
        'Seu registro pode fazer a diferença',
      ];
      const descriptions = [
        'Obras em Copacabana',
        'Conheça as regiões acompanhadas',
        '78 dB simulados em Av. Pres. Vargas',
        'Explore como os relatos compõem o mapa',
      ];
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TapTarget(
          label: 'Abrir notificação ${titles[i]}',
          onTap: () {
            data.markRead(i);
            switch (i) {
              case 0:
                _openReport(data.report('seed-obras')!);
              case 1:
                _select(DemoScreen.profile);
              case 2:
                _openMap('vargas');
              default:
                _go(DemoScreen.protection);
            }
          },
          child: DemoCard(
            radius: 12,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  data.readNotifications.contains(i)
                      ? CupertinoIcons.checkmark_circle
                      : CupertinoIcons.circle_fill,
                  size: 14,
                  color: data.readNotifications.contains(i)
                      ? Design.muted
                      : Design.magenta,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _text(titles[i], weight: FontWeight.w600),
                      _gap(4),
                      _text(descriptions[i], size: 12, color: Design.muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }),
  ]);
}
