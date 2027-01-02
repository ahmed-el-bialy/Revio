import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_arguments.dart';
import '../../../core/routing/route_names.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import '../logic/quiz_cubit.dart';
import '../logic/quiz_history_cubit.dart';
import 'widgets/quiz_exit_dialog.dart';
import 'widgets/quiz_in_progress_view.dart';
import 'widgets/quiz_setup_view.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final QuizCubit _quizCubit;
  Set<String> _lastTopics = {'All'};

  @override
  void initState() {
    super.initState();
    _quizCubit = QuizCubit(
      onQuizSaved: () {
        if (mounted) {
          context.read<QuizHistoryCubit>().loadHistory();
        }
      },
    );
  }

  @override
  void dispose() {
    _quizCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _quizCubit,
      child: BlocConsumer<QuizCubit, QuizState>(
        listener: (context, state) async {
          if (state is QuizCompleted) {
            await context.pushNamed(
              RouteNames.quizResults,
              extra: QuizResultsArgs(
                totalQuestions: state.totalCards,
                correctCount: state.correctCount,
                wrongCount: state.wrongCount,
                mode: state.quizMode,
                topics: _lastTopics,
                missedCards: state.missedCards,
              ),
            );
            if (!mounted) return;
            _quizCubit.emitShowTopicSelection();
          }
        },
        builder: (context, quizState) {
          return PopScope(
            canPop: quizState is! QuizInProgress,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              if (quizState is QuizInProgress) {
                final leave = await QuizExitDialog.show(context);
                if (leave && mounted) {
                  _quizCubit.emitShowTopicSelection();
                }
              }
            },
            child: BlocBuilder<GetAllCardsCubit, GetAllCardsState>(
              builder: (context, cardsState) {
                final cards = cardsState is CardsLoadedSuccess
                    ? cardsState.cards
                    : <CardModel>[];

                if (quizState is QuizInProgress) {
                  return QuizInProgressView(state: quizState);
                }
                return QuizSetupView(
                  cards: cards,
                  onStartQuiz: (mode, filtered, topics) {
                    _lastTopics = topics;
                    _quizCubit.emitStartQuiz(filtered, mode: mode);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
