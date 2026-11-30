// Componentes compartilhados usados nas proximas entregas.
// ignore_for_file: unused_element
part of '../app.dart';

extension _SharedPresentation on _SomBomAppState {
  Widget _errorBox() => _formError == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(_formError!, style: Design.text(13, color: Design.red)),
          ),
        );
  Widget _avatar(
    double size, {
    String? initials,
    double fontSize = 20,
    int? avatar,
  }) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: [
        Design.purple,
        Design.magenta,
        const Color(0xff226a9b),
      ][avatar ?? data.avatar],
      shape: BoxShape.circle,
    ),
    child: _text(
      initials ?? data.initials,
      size: fontSize,
      weight: FontWeight.w700,
      color: Colors.white,
    ),
  );
  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} · ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  Widget _emptyState(
    String title,
    String message, {
    String? action,
    VoidCallback? onAction,
  }) => DemoCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _text(title, weight: FontWeight.w700),
        _gap(8),
        _text(message, size: 13, color: Design.muted),
        if (action != null) ...[
          _gap(12),
          DemoButton(action, onPressed: onAction),
        ],
      ],
    ),
  );
  Widget _acousticHeader() => SizedBox(
    height: 45,
    child: Row(
      children: [
        SizedBox(
          width: 48,
          child: IconButton(
            tooltip: 'Voltar',
            onPressed: _back,
            icon: const Icon(
              CupertinoIcons.chevron_left,
              size: 18,
              color: Design.acousticMuted,
            ),
          ),
        ),
        Expanded(
          child: _text(
            switch (screen) {
              DemoScreen.meter => 'Medidor de Ruído',
              DemoScreen.map => 'Mapa de Ruído',
              DemoScreen.report => 'Registrar Incômodo',
              _ => 'Proteção Auditiva',
            },
            size: 18,
            weight: FontWeight.w700,
            align: TextAlign.center,
          ),
        ),
        SizedBox(
          width: 48,
          child: IconButton(
            tooltip: 'Como funciona a demonstração',
            onPressed: () => _message(
              'Tudo é simulado',
              'Explore o mapa ilustrativo, altere os cenários do medidor e crie relatos fictícios. Não usamos microfone, GPS ou servidores. Suas alterações de teste ficam salvas neste dispositivo.',
            ),
            icon: const Icon(
              CupertinoIcons.info_circle,
              size: 19,
              color: Design.acousticMuted,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _regionSelector(
    String id,
    ValueChanged<String>? onChange, {
    String label = 'Região simulada',
  }) => DropdownButtonFormField<String>(
    key: ValueKey('$label-$id'),
    initialValue: id,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      labelStyle: Design.text(12, color: Design.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Design.border),
      ),
    ),
    style: Design.text(14, color: Theme.of(_ui).colorScheme.onSurface),
    items: DemoState.regions
        .map((r) => DropdownMenuItem(value: r.id, child: Text(r.name)))
        .toList(),
    onChanged: onChange == null ? null : (id) => onChange(id!),
  );
  String _duration(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  Widget _measurementStats(List<int> samples) => Row(
    children: [
      _metric('Mínimo', '${samples.reduce((a, b) => a < b ? a : b)}'),
      _metric('Média', '${DemoState.energyAverage(samples).round()}'),
      _metric('Máximo', '${samples.reduce((a, b) => a > b ? a : b)}'),
    ],
  );
  Widget _metric(String label, String value) => Expanded(
    child: Column(
      children: [
        _text('$value dB', size: 18, weight: FontWeight.w700),
        _gap(4),
        _text(label, size: 11, color: Design.muted),
      ],
    ),
  );
}
