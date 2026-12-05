import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_admin/core/network/network_caller.dart';
import 'package:salon_admin/core/network/network_response.dart';
import 'package:salon_admin/core/network/token_storage.dart';
import 'package:salon_admin/core/widgets/app_switch.dart';
import 'package:salon_admin/features/services/bloc/service_bloc.dart';
import 'package:salon_admin/features/services/bloc/service_event.dart';
import 'package:salon_admin/features/services/data/service_model.dart';
import 'package:salon_admin/features/services/data/service_repository.dart';
import 'package:salon_admin/features/services/presentation/widgets/services_tab.dart';

class _DelayedToggleRepo extends ServiceRepository {
  final Completer<NetworkResponse<ServiceModel>> toggleCompleter;

  _DelayedToggleRepo(this.toggleCompleter)
      : super(NetworkCaller(tokenStorage: TokenStorage()));

  @override
  Future<NetworkResponse<List<ServiceModel>>> listServices() async {
    return NetworkResponse.ok(
      data: const [
        ServiceModel(
          id: 'sv1',
          name: 'ক্লাসিক হেয়ার কাট',
          category: 'চুল',
          price: 150,
          durationMinutes: 25,
          isActive: true,
        ),
      ],
    );
  }

  @override
  Future<NetworkResponse<ServiceModel>> toggleService(String id) => toggleCompleter.future;
}

void main() {
  testWidgets('AppSwitch shows CircularProgressIndicator inside thumb while loading and blocks taps', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppSwitch(value: true, loading: true, onChanged: (_) => tapped++),
      ),
    ));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppSwitch));
    expect(tapped, 0);
  });

  testWidgets('ServicesTab shows thumb loader on AppSwitch while toggle API is running', (tester) async {
    final completer = Completer<NetworkResponse<ServiceModel>>();
    late ServiceBloc bloc;

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider(
        create: (_) {
          bloc = ServiceBloc(_DelayedToggleRepo(completer))..add(const ServicesFetched());
          return bloc;
        },
        child: const Scaffold(body: ServicesTab()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(AppSwitch), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.byType(AppSwitch));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(NetworkResponse.ok(
      data: const ServiceModel(
        id: 'sv1',
        name: 'ক্লাসিক হেয়ার কাট',
        category: 'চুল',
        price: 150,
        durationMinutes: 25,
        isActive: false,
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(bloc.state.services.first.isActive, isFalse);
  });
}
