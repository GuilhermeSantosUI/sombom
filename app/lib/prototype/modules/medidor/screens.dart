part of '../../app.dart';

extension _MeterModule on _SomBomAppState {
  Widget _meter() {
    final ongoing = data.measuring || data.paused;
    final values = data.samples;
    return _scroll([
      Row(
        children: [
          Expanded(
            child: _text(
              'Explore um cenário sonoro',
              size: 15,
              weight: FontWeight.w600,
            ),
          ),
          _text(
            'SIMULADO',
            size: 10,
            color: Design.magenta,
            weight: FontWeight.w700,
          ),
        ],
      ),
      _gap(12),
      DemoSegments(
        labels: DemoState.scenarios,
        selected: data.scenario,
        onChanged: (i) {
          if (ongoing) {
            _toast('Finalize esta medição antes de trocar o cenário.');
            return;
          }
          _update(() => data.scenario = i);
        },
      ),
      _gap(12),
      _regionSelector(
        data.measurementRegionId,
        ongoing ? null : (id) => _update(() => data.measurementRegionId = id),
      ),
      _gap(16),
      Center(
        child: NoiseGauge(level: data.level, active: data.measuring),
      ),
      _gap(12),
      Center(
        child: Column(
          children: [
            _text(
              data.measuring
                  ? 'Medição em andamento · ${_duration(values.length)}'
                  : data.paused
                  ? 'Medição pausada · ${_duration(values.length)}'
                  : 'NÍVEL ATUAL',
              size: 12,
              color: Design.acousticMuted,
            ),
            _gap(4),
            _text(
              DemoState.classification(data.level),
              size: 28,
              weight: FontWeight.w700,
              color: noiseColor(data.level),
            ),
          ],
        ),
      ),
      _gap(16),
      DemoButton(
        data.measuring
            ? 'Pausar medição'
            : data.paused
            ? 'Continuar medição'
            : 'Medir Ruído',
        blue: true,
        onPressed: _toggleDemo,
      ),
      if (ongoing) ...[
        _gap(8),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _finishMeasurement,
            child: const Text('Finalizar e ver resultado'),
          ),
        ),
      ],
      _gap(16),
      if (values.isNotEmpty) ...[
        DemoCard(
          acoustic: true,
          bordered: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _text(
                      ongoing ? 'Nesta medição' : 'Último resultado',
                      weight: FontWeight.w600,
                    ),
                  ),
                  _text(
                    _duration(values.length),
                    size: 12,
                    color: Design.muted,
                  ),
                ],
              ),
              _gap(12),
              _measurementStats(values),
              _gap(12),
              NoiseChart(samples: values),
              _gap(6),
              _text(
                'Evolução simulada · uma amostra por segundo',
                size: 10,
                color: Design.muted,
              ),
            ],
          ),
        ),
        _gap(12),
      ],
      if (!ongoing && data.latestMeasurement != null) ...[
        DemoButton(
          'Usar resultado em um relato',
          onPressed: () => _prepareReport(measurement: data.latestMeasurement),
        ),
        _gap(8),
      ],
      Center(
        child: TextButton.icon(
          onPressed: () {
            _stopDemo();
            _prepareReport(measurement: data.latestMeasurement);
          },
          icon: const FigmaAsset('8e622.svg', size: 16),
          label: const Text('Registrar incômodo sonoro agora'),
        ),
      ),
      Row(
        children: [
          Expanded(
            child: _text('Histórico de medições', weight: FontWeight.w700),
          ),
          TextButton(
            onPressed: _measurementHistory,
            child: Text('Ver ${data.measurements.length}'),
          ),
        ],
      ),
      _text(
        'O microfone não é usado. A simulação pausa ao sair do app e termina ao trocar de tela.',
        size: 11,
        color: Design.muted,
      ),
    ], padding: 20);
  }

  void _toggleDemo() {
    if (data.measuring) {
      _timer?.cancel();
      _timer = null;
      data.pauseMeasurement();
      return;
    }
    data.startMeasurement(resume: data.paused);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      data.tickMeasurement();
      if (data.samples.length >= 180) {
        _finishMeasurement();
      }
    });
  }

  void _finishMeasurement() {
    _stopDemo();
    _toast('Resultado simulado salvo no histórico.');
  }

  Future<void> _measurementHistory() => showModalBottomSheet<void>(
    context: _ui,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .65,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _text('Histórico de medições', size: 20, weight: FontWeight.w700),
            _gap(16),
            if (data.measurements.isEmpty)
              _text(
                'Suas medições simuladas aparecerão aqui. Inicie e finalize uma medição para testar.',
                color: Design.muted,
              ),
            ...data.measurements.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DemoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _text(
                        '${m.scenario} · ${DemoState.region(m.regionId).name}',
                        weight: FontWeight.w600,
                      ),
                      _gap(6),
                      _text(
                        '${_date(m.when)} · ${_duration(m.seconds)}',
                        size: 12,
                        color: Design.muted,
                      ),
                      _gap(12),
                      _measurementStats(m.samples),
                      _gap(12),
                      DemoButton(
                        'Criar relato com esta medição',
                        onPressed: () {
                          Navigator.pop(context);
                          _prepareReport(measurement: m);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
