part of '../../app.dart';

extension _AccountProfileModule on _SomBomAppState {
  Widget _profile() => _scroll([
    Row(
      children: [
        Expanded(
          child: TapTarget(
            label: 'Opções do perfil',
            onTap: _profileMenu,
            child: Row(
              children: [
                _avatar(64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _text(data.name, size: 18, weight: FontWeight.w700),
                      _gap(4),
                      _text(data.bio, size: 12, color: Design.muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Abrir ajustes',
          onPressed: () => _go(DemoScreen.settings),
          icon: const Icon(
            CupertinoIcons.settings,
            color: Design.muted,
            size: 21,
          ),
        ),
      ],
    ),
    _gap(18),
    DemoCard(
      radius: 12,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _stat('${data.reports.length}', 'Relatos'),
          _stat('${data.watchedRegions.length}', 'Zonas'),
          _stat('${data.points}', 'Pontos'),
        ],
      ),
    ),
    _gap(18),
    Row(
      children: [
        Expanded(child: _text('Medições salvas', weight: FontWeight.w700)),
        TextButton(
          onPressed: _measurementHistory,
          child: Text('Ver ${data.measurements.length}'),
        ),
      ],
    ),
    _gap(12),
    _text('Regiões acompanhadas', weight: FontWeight.w600),
    _gap(10),
    if (data.watchedRegions.isEmpty)
      _text(
        'Toque na estrela de uma região no mapa para acompanhar.',
        size: 12,
        color: Design.muted,
      ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: data.watchedRegions
          .map(
            (id) => ActionChip(
              label: Text(DemoState.region(id).name, style: Design.text(12)),
              avatar: const Icon(
                CupertinoIcons.star_fill,
                size: 14,
                color: Design.magenta,
              ),
              onPressed: () => _openMap(id),
            ),
          )
          .toList(),
    ),
    _gap(20),
    Row(
      children: [
        Expanded(child: _text('Meus relatos', weight: FontWeight.w700)),
        TextButton(
          onPressed: () => _prepareReport(),
          child: const Text('Criar relato'),
        ),
      ],
    ),
    _gap(8),
    if (data.reports.isEmpty)
      _emptyState(
        'Seu primeiro relato começa aqui',
        'Escolha uma região e registre um incômodo fictício.',
      ),
    ...data.reports.map(
      (r) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TapTarget(
          label: 'Abrir meu relato ${r.id}',
          onTap: () => _openReport(r),
          child: DemoCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _text(r.displayTitle, weight: FontWeight.w600),
                      _gap(4),
                      _text(_date(r.when), size: 11, color: Design.muted),
                    ],
                  ),
                ),
                DbBadge('${r.level} dB', color: noiseColor(r.level)),
              ],
            ),
          ),
        ),
      ),
    ),
  ]);
  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        _text(value, size: 18, weight: FontWeight.w700, color: Design.purple),
        _gap(2),
        _text(label, size: 11, color: Design.muted),
      ],
    ),
  );
  Future<void> _profileMenu() => showModalBottomSheet<void>(
    context: _ui,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(CupertinoIcons.person_crop_circle),
            title: const Text('Editar perfil'),
            onTap: () {
              Navigator.pop(context);
              _openEdit();
            },
          ),
          ListTile(
            leading: const Icon(CupertinoIcons.settings),
            title: const Text('Ajustes'),
            onTap: () {
              Navigator.pop(context);
              _go(DemoScreen.settings);
            },
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Demonstração com dados fictícios salvos neste dispositivo.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ),
  );
}
