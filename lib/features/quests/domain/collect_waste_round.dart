import 'dart:math';

class WasteTarget {
  const WasteTarget(this.sequence, this.cell, this.kind);
  final int sequence;
  final int cell;
  final int kind;
}

// Pure game rules. The ViewModel supplies elapsed time and schedules ticks.
class CollectWasteRound {
  CollectWasteRound({
    required int startedAt,
    required this.minScore,
    Random? random,
  }) : _random = random ?? Random(),
       _deadline = startedAt + 20000,
       _targetDeadline = startedAt + 1400 {
    _target = WasteTarget(0, _random.nextInt(9), _random.nextInt(3));
  }
  final Random _random;
  final int _deadline;
  int _targetDeadline;
  late WasteTarget _target;
  int _score = 0, _seconds = 20;
  final int minScore;
  WasteTarget get target => _target;
  int get score => _score;
  int get seconds => _seconds;

  void _next(int now) {
    _target = WasteTarget(
      _target.sequence + 1,
      (_target.cell + 1 + _random.nextInt(8)) % 9,
      _random.nextInt(3),
    );
    _targetDeadline = now + 1400;
  }

  bool collect(WasteTarget tapped, int now) {
    if (tapped != _target || now >= _deadline || now >= _targetDeadline) {
      return false;
    }
    _score++;
    _next(now);
    return true;
  }

  bool tick(int now) {
    if (now >= _deadline) {
      _seconds = 0;
      return true;
    }
    _seconds = (_deadline - now + 999) ~/ 1000;
    if (now >= _targetDeadline) _next(now);
    return false;
  }
}
