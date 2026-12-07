// Struttura dell'app: barra in basso (Home, Mappa, Scrivi, Notifiche, Profilo) e apertura delle destinazioni
// che arrivano da notifiche push e link.
import 'ai.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../dati/stato.dart';
import '../tema.dart';
import 'feed.dart';
import 'mappa.dart';
import 'naviga.dart';
import 'notifiche.dart';
import 'primo_accesso.dart';
import 'scrivi.dart';
import 'utente.dart';

class SchermataHome extends StatefulWidget {
  const SchermataHome({super.key});

  @override
  State<SchermataHome> createState() => _SchermataHomeState();
}

class _SchermataHomeState extends State<SchermataHome> with WidgetsBindingObserver {
  int _scheda = 0;
  final _feed = GlobalKey<SchermataFeedState>();
  final _notifiche = GlobalKey<SchermataNotificheState>();
  Timer? _orologio;
  bool _benvenutoProposto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    stato.addListener(_cambio);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cambio();
      if (!tkPlay) proponiAggiornamento(context, avvisaSeAggiornata: false);
    });
    // contatore delle notifiche aggiornato anche senza push (ogni 2 minuti con l'app aperta)
    _orologio = Timer.periodic(const Duration(minutes: 2), (_) => stato.ricarica());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stato.removeListener(_cambio);
    _orologio?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) stato.ricarica();
  }

  void _cambio() {
    // benvenuto al primo accesso, una volta sola (appena arrivano i dati della persona)
    if (!_benvenutoProposto && stato.io?.guida != null && mounted) {
      _benvenutoProposto = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) proponiBenvenuto(context);
      });
    }
    final vai = stato.daAprire;
    if (vai == null || !mounted) {
      if (mounted) setState(() {});
      return;
    }
    stato.daAprire = null;
    switch (vai['tipo']) {
      case 'mappa':
        setState(() => _scheda = 1);
      case 'notifiche':
        setState(() => _scheda = 3);
        _notifiche.currentState?.aggiorna();
      default:
        final ctx = chiaveNavigazione.currentContext ?? context;
        apriDestinazione(ctx, vai);
    }
  }

  Future<void> _scrivi() async {
    final p = await apriScrivi(context);
    if (p != null) {
      setState(() => _scheda = 0);
      _feed.currentState?.aggiornaTutto();
    }
  }

  @override
  Widget build(BuildContext context) {
    final io = stato.io;
    final n = stato.notifiche;
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _scheda,
            children: [
              SchermataFeed(key: _feed),
              const SchermataMappa(),
              const SizedBox.shrink(),
              SchermataNotifiche(key: _notifiche),
              if (io != null)
                SchermataUtente(key: ValueKey('io-${io.username}'), username: io.username, mio: true)
              else
                const SizedBox.shrink(),
            ],
          ),
          // triburba-ai: la bolla in basso a destra, sopra la barra (come nell'app Paydea)
          const Positioned(right: 16, bottom: 16, child: BollaAi()),
        ],
      ),
      // il + in una bolla rotonda al centro, mezza fuori dalla barra (uguale alla webapp)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Semantics(
        button: true,
        label: 'Scrivi',
        child: GestureDetector(
          onTap: _scrivi,
          child: Container(
            width: 62,
            height: 62,
            margin: const EdgeInsets.only(top: 40),
            decoration: BoxDecoration(
              gradient: gradienteBottone,
              shape: BoxShape.circle,
              border: Border.all(color: vernice2, width: 5),
              boxShadow: [BoxShadow(color: terracotta.withValues(alpha: .3), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Icon(Icons.add_rounded, color: bianco, size: 30),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _scheda,
        // solo icone: il nome resta per chi usa la lettura dello schermo
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        onDestinationSelected: (i) {
          if (i == 2) {
            _scrivi();
            return;
          }
          if (i == 3) _notifiche.currentState?.aggiorna();
          setState(() => _scheda = i);
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map_rounded), label: 'Mappa'),
          // posto della bolla: vuoto, il tocco apre comunque Scrivi
          const NavigationDestination(icon: SizedBox(width: 62, height: 24), label: 'Scrivi'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: n > 0,
              label: Text(n > 99 ? '99+' : '$n'),
              backgroundColor: pompeiano,
              child: const Icon(Icons.notifications_none_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: n > 0,
              label: Text(n > 99 ? '99+' : '$n'),
              backgroundColor: pompeiano,
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Notifiche',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profilo'),
        ],
      ),
    );
  }
}
