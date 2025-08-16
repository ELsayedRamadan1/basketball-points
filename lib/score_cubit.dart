import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

@immutable
class ScoreState {
  final int teamA;
  final int teamB;
  const ScoreState({required this.teamA, required this.teamB});
}

class ScoreCubit extends Cubit<ScoreState> {
  final List<ScoreState> _history = [];

  ScoreCubit() : super(const ScoreState(teamA: 0, teamB: 0));

  void _saveHistory() {
    _history.add(state);
    if (_history.length > 100) _history.removeAt(0);
  }

  void addPointsA(int pts) {
    _saveHistory();
    emit(ScoreState(teamA: state.teamA + pts, teamB: state.teamB));
  }

  void addPointsB(int pts) {
    _saveHistory();
    emit(ScoreState(teamA: state.teamA, teamB: state.teamB + pts));
  }

  void reset() {
    _saveHistory();
    emit(const ScoreState(teamA: 0, teamB: 0));
  }

  void undo() {
    if (_history.isNotEmpty) {
      final last = _history.removeLast();
      emit(last);
    }
  }
}
