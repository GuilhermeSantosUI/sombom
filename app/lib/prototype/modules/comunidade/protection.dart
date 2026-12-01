part of '../../app.dart';

extension _ProtectionModule on _SomBomAppState {
  Widget _protection() => _scroll([
    DemoCard(
      acoustic: true,
      bordered: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FigmaAsset('26d97.svg', size: 18),
              const SizedBox(width: 8),
              _text('Bem-estar acústico', size: 16, weight: FontWeight.w700),
            ],
          ),
          _gap(8),
          _text(
            'Proteja sua audição e seu bem-estar. Confira dicas práticas desenvolvidas por especialistas para reduzir a exposição ao ruído prejudicial.',
            size: 13,
            color: Design.acousticMuted,
            height: 18 / 13,
          ),
        ],
      ),
    ),
    _gap(16),
    _tip(
      'cf360.svg',
      'Use protetores auriculares',
      'Em locais com ruído acima de 70 dB, utilize proteção para preservar sua audição de danos.',
    ),
    _gap(10),
    _tip(
      '525d3.svg',
      'Janelas antirruído',
      'Invista em esquadrias com vedação acústica para diminuir em até 50% o ruído externo.',
    ),
    _gap(10),
    _tip(
      '62933.svg',
      'Rotina de sono protetora',
      'Evite exposição a ruídos intensos 1h antes de dormir para aumentar a qualidade de seu descanso.',
    ),
    _gap(10),
    _tip(
      '6b2cf.svg',
      'Volume consciente',
      'Mantenha fones de ouvido sempre abaixo de 60% do volume máximo do seu dispositivo.',
    ),
    _gap(16),
    DemoCard(
      acoustic: true,
      bordered: true,
      radius: 12,
      padding: const EdgeInsets.all(12),
      child: _text(
        'Recomendações baseadas na norma técnica ABNT NBR 10151 — Acústica — Medição e avaliação de níveis de pressão sonora em áreas habitadas.',
        size: 11,
        color: const Color(0xff646468),
        height: 15 / 11,
      ),
    ),
  ], padding: 20);
  Widget _tip(String asset, String title, String text) => DemoCard(
    acoustic: true,
    bordered: true,
    radius: 14,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Design.acousticBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: FigmaAsset(asset, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _text(title, weight: FontWeight.w700),
              _gap(4),
              _text(
                text,
                size: 11,
                color: Design.acousticMuted,
                height: 14 / 11,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
