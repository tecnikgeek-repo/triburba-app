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

class _SchermataHomeState extends State<SchermataHome>
    with WidgetsBindingObserver {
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
    _orologio = Timer.periodic(
      const Duration(minutes: 2),
      (_) => stato.ricarica(),
    );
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
                SchermataUtente(
                  key: ValueKey('io-${io.username}'),
                  username: io.username,
                  mio: true,
                )
              else
                const SizedBox.shrink(),
            ],
          ),
          // triburba-ai: la bolla in basso a destra, sopra la barra (come nell'app Paydea)
          const Positioned(right: 16, bottom: 16, child: BollaAi()),
        ],
      ),
      // barra sospesa con il taglio tondo attorno al + (stile app di banca, uguale alla webapp)
      bottomNavigationBar: _BarraSospesa(
        scheda: _scheda,
        notifiche: n,
        onScrivi: _scrivi,
        onScheda: (i) {
          if (i == 3) _notifiche.currentState?.aggiorna();
          setState(() => _scheda = i);
        },
      ),
    );
  }
}

/// Barra sospesa: pillola staccata dai bordi, taglio tondo in alto al centro dove siede il +,
/// voce attiva con pastiglia e puntino. Solo icone: il nome resta per la lettura dello schermo.
class _BarraSospesa extends StatelessWidget {
  const _BarraSospesa({required this.scheda, required this.notifiche, required this.onScrivi, required this.onScheda});

  final int scheda;
  final int notifiche;
  final VoidCallback onScrivi;
  final ValueChanged<int> onScheda;

  static const double _alta = 62; // altezza della pillola
  static const double _bolla = 56; // diametro del +
  static const double _sopra = 22; // quanto la bolla esce sopra la pillola

  @override
  Widget build(BuildContext context) {
    final basso = MediaQuery.paddingOf(context).bottom;
    Widget voce(int i, IconData spenta, IconData accesa, String nome, {int numero = 0}) {
      final attiva = scheda == i;
      Widget icona = Icon(attiva ? accesa : spenta, size: 26, color: attiva ? terracotta : muto);
      if (numero > 0) {
        icona = Badge(label: Text(numero > 99 ? '99+' : '$numero'), backgroundColor: pompeiano, child: icona);
      }
      return Expanded(
        child: Semantics(
          button: true,
          selected: attiva,
          label: nome,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onScheda(i),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 62,
                height: 46,
                decoration: BoxDecoration(
                  color: attiva ? terracotta.withValues(alpha: .16) : Colors.transparent,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    icona,
                    if (attiva)
                      Positioned(
                        bottom: 4,
                        child: Container(width: 5, height: 5, decoration: BoxDecoration(color: terracotta, shape: BoxShape.circle)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      color: vernice,
      padding: EdgeInsets.fromLTRB(14, 0, 14, basso > 0 ? basso + 4 : 12),
      child: SizedBox(
        height: _alta + _sopra,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: _sopra,
              child: CustomPaint(
                painter: _FondoBarra(fondo: superficie, bordo: linea2, raggioTaglio: _bolla / 2 + 7, centroTaglio: _bolla / 2 - _sopra),
                child: Row(
                  children: [
                    voce(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                    voce(1, Icons.map_outlined, Icons.map_rounded, 'Mappa'),
                    const SizedBox(width: _bolla + 20),
                    voce(3, Icons.notifications_none_rounded, Icons.notifications_rounded, 'Notifiche', numero: notifiche),
                    voce(4, Icons.person_outline_rounded, Icons.person_rounded, 'Profilo'),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Scrivi',
                  child: GestureDetector(
                    onTap: onScrivi,
                    child: Container(
                      width: _bolla,
                      height: _bolla,
                      decoration: BoxDecoration(gradient: gradienteBottone, shape: BoxShape.circle),
                      child: const Icon(Icons.add_rounded, color: bianco, size: 30),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fondo della barra: pillola col taglio tondo in alto al centro, filo sottile tutto intorno.
class _FondoBarra extends CustomPainter {
  _FondoBarra({required this.fondo, required this.bordo, required this.raggioTaglio, required this.centroTaglio});

  final Color fondo, bordo;
  final double raggioTaglio, centroTaglio;

  @override
  void paint(Canvas canvas, Size size) {
    final pillola = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)));
    final taglio = Path()..addOval(Rect.fromCircle(center: Offset(size.width / 2, centroTaglio), radius: raggioTaglio));
    final forma = Path.combine(PathOperation.difference, pillola, taglio);
    canvas.drawPath(forma, Paint()..color = fondo);
    canvas.drawPath(forma, Paint()..color = bordo..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_FondoBarra old) => old.fondo != fondo || old.bordo != bordo;
}
