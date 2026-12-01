part of '../../app.dart';

extension _MapModule on _SomBomAppState {
  List<DemoReport> get _mapReports =>
      data.filtered(period: _mapPeriod, type: DemoState.types[_mapType]);
  Widget _map() {
    final points = _mapReports;
    final selected = _mapRegionId == null
        ? <DemoReport>[]
        : points.where((r) => r.regionId == _mapRegionId).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            children: [
              DemoSegments(
                labels: const ['Agora', 'Hoje', '7 dias', '30 dias', 'Tudo'],
                selected: _mapPeriod,
                onChanged: (i) => _update(() => _mapPeriod = i),
              ),
              _gap(8),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: List.generate(
                    DemoState.types.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(
                          DemoState.types[i],
                          style: Design.text(
                            12,
                            color: _mapType == i ? Colors.white : null,
                          ),
                        ),
                        selected: _mapType == i,
                        selectedColor: Design.magenta,
                        showCheckmark: false,
                        onSelected: (_) => _update(() => _mapType = i),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: MockNoiseMap(
                  reports: points,
                  heat: _mapHeat,
                  focusRegionId: _mapFocusId,
                  selectedRegionId: _mapRegionId,
                  onRegionTap: (id) {
                    _update(() => _mapRegionId = id);
                    _regionInfo(id);
                  },
                ),
              ),
              Positioned(
                left: 10,
                top: 8,
                child: TapTarget(
                  label: _mapHeat
                      ? 'Exibir apenas pontos'
                      : 'Exibir mapa de calor',
                  onTap: () => _update(() => _mapHeat = !_mapHeat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Design.acousticSurface,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Design.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _mapHeat
                              ? CupertinoIcons.flame_fill
                              : CupertinoIcons.map_pin,
                          size: 15,
                          color: Design.magenta,
                        ),
                        const SizedBox(width: 6),
                        _text(
                          _mapHeat ? 'Calor' : 'Pontos',
                          size: 12,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (points.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: DemoCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _text(
                            'Nenhum relato neste filtro',
                            weight: FontWeight.w700,
                          ),
                          _gap(8),
                          _text(
                            'Amplie o período ou veja todas as fontes.',
                            size: 12,
                            color: Design.muted,
                          ),
                          TextButton(
                            onPressed: () => _update(() {
                              _mapPeriod = 4;
                              _mapType = 0;
                            }),
                            child: const Text('Limpar filtros'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_mapRegionId != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TapTarget(
              label: 'Explorar região selecionada',
              onTap: () => _regionInfo(_mapRegionId!),
              child: DemoCard(
                padding: const EdgeInsets.all(12),
                radius: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _text(
                            DemoState.region(_mapRegionId!).name,
                            weight: FontWeight.w600,
                          ),
                          _gap(2),
                          _text(
                            selected.isEmpty
                                ? 'Sem relatos neste filtro'
                                : '${selected.length} relato(s) · ${DemoState.energyAverage(selected.map((r) => r.level)).round()} dB',
                            size: 11,
                            color: Design.muted,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Mostrar todas as regiões',
                      onPressed: () => _update(() {
                        _mapRegionId = null;
                        _mapFocusId = null;
                      }),
                      icon: const Icon(CupertinoIcons.xmark_circle, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: DemoCard(
            acoustic: true,
            bordered: true,
            padding: const EdgeInsets.all(12),
            radius: 12,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _text('Legenda de Ruído', weight: FontWeight.w700),
                    ),
                    _text(
                      '${points.length} relato(s)',
                      size: 11,
                      color: Design.muted,
                    ),
                  ],
                ),
                _gap(8),
                Row(
                  children: [
                    _legend('Silêncio', '<50 dB', Design.green),
                    const SizedBox(width: 8),
                    _legend('Moderado', '50–70 dB', Design.yellow),
                    const SizedBox(width: 8),
                    _legend('Alto', '>70 dB', Design.red),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _legend(String label, String range, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        _gap(4),
        _text(label, size: 11, weight: FontWeight.w600),
        _text(range, size: 10, color: Design.muted),
      ],
    ),
  );
  Future<void> _regionInfo(String id) => showModalBottomSheet<void>(
    context: _ui,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final reports = _mapReports.where((r) => r.regionId == id).toList();
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .7,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _text(
                        DemoState.region(id).name,
                        size: 20,
                        weight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Acompanhar região',
                      onPressed: () => data.toggleWatch(id),
                      icon: Icon(
                        data.watchedRegions.contains(id)
                            ? CupertinoIcons.star_fill
                            : CupertinoIcons.star,
                        color: Design.magenta,
                      ),
                    ),
                  ],
                ),
                _text(
                  'Região fictícia · ${reports.length} relato(s) no filtro atual',
                  size: 12,
                  color: Design.muted,
                ),
                _gap(16),
                if (reports.isNotEmpty)
                  _measurementStats(reports.map((r) => r.level).toList()),
                _gap(16),
                Row(
                  children: [
                    Expanded(
                      child: DemoButton(
                        'Medir aqui',
                        onPressed: () {
                          Navigator.pop(context);
                          data.measurementRegionId = id;
                          _go(DemoScreen.meter);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DemoButton(
                        'Registrar aqui',
                        onPressed: () {
                          Navigator.pop(context);
                          _prepareReport(regionId: id);
                        },
                      ),
                    ),
                  ],
                ),
                _gap(16),
                if (reports.isEmpty)
                  _text(
                    'Nenhum relato neste período. Você pode contribuir com um registro simulado.',
                    color: Design.muted,
                  ),
                ...reports.map(
                  (r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: _text(r.displayTitle, weight: FontWeight.w600),
                    subtitle: _text(
                      '${r.type} · ${_date(r.when)}',
                      size: 11,
                      color: Design.muted,
                    ),
                    trailing: DbBadge(
                      '${r.level} dB',
                      color: noiseColor(r.level),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openReport(r);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
