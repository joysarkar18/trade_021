import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MarketBloc>(
          create: (context) => sl<MarketBloc>(),
        ),
      ],
      child: const MarketView(),
    );
  }
}

class MarketView extends StatelessWidget {
  const MarketView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
      ),
      body: BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          return Center(
            child: Text('Welcome to Market page!'),
          );
        },
      ),
    );
  }
}
