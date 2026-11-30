// Dati che arrivano da triburba.it, con letture tipizzate sopra il JSON.

int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
String? _s(dynamic v) => v == null ? null : '$v';
List<String> _l(dynamic v) => v is List ? v.map((e) => '$e').toList() : const [];

/// Nomi completi delle persone taggate ({username minuscolo: nome}), raccolti dai post e dai commenti che manda il server:
/// il testo mostra «Angelo Visone» al posto di @angelovisone (come sul sito).
final nomiMenzioni = <String, String>{};

String _conMenzioni(dynamic menzioni, String testo) {
  if (menzioni is Map) menzioni.forEach((k, v) => nomiMenzioni['$k'.toLowerCase()] = '$v');
  return testo;
}

/// Una persona come compare accanto a post e commenti.
class Faccia {
  Faccia(Map<String, dynamic> j)
    : username = _s(j['username']) ?? '',
      nome = _s(j['nome']) ?? _s(j['username']) ?? '',
      foto = _s(j['foto']),
      iniziali = _s(j['iniziali']) ?? '?',
      colori = _l(j['colori']),
      bot = j['bot'] == true,
      stemma = j['stemma'] is Map ? Stemma(j['stemma'] as Map<String, dynamic>) : null;

  final String username, nome, iniziali;
  final String? foto;
  final List<String> colori;
  final bool bot;
  final Stemma? stemma;
}

class Stemma {
  Stemma(Map<String, dynamic> j) : url = _s(j['url']) ?? '', nome = _s(j['nome']) ?? '', attesa = j['attesa'] == true;

  final String url, nome;
  final bool attesa;
}

class QuartiereBreve {
  QuartiereBreve(Map<String, dynamic> j) : nome = _s(j['nome']) ?? '', slug = _s(j['slug']), colore = _s(j['colore']) ?? '#e0663a';

  final String nome, colore;
  final String? slug;
}

class Reazioni {
  Reazioni(Map<String, dynamic> j) : n = _i(j['n']), mia = _s(j['mia']), top = _l(j['top']), chi = _s(j['chi']) ?? '';

  int n;
  String? mia;
  List<String> top;
  String chi;
}

class Portata {
  Portata(Map<String, dynamic> j)
    : livello = _s(j['livello']) ?? '',
      nome = _s(j['nome']) ?? '',
      slug = _s(j['slug']),
      colore = _s(j['colore']) ?? '#e0663a',
      attesa = j['attesa'] == true;

  final String livello, nome, colore;
  final String? slug;
  final bool attesa;
}

/// Una tappa del tam-tam (27/11/2026): origine → Napoli → provincia → Campania.
/// [stato]: «fatta» (raggiunta), «corso» (la prossima, con [n] su [soglia] posti), «vuota» (da fare).
class Tappa {
  Tappa(Map<String, dynamic> j)
    : livello = _s(j['livello']) ?? '',
      nome = _s(j['nome']) ?? '',
      titolo = _s(j['titolo']) ?? '',
      stato = _s(j['stato']) ?? 'vuota',
      info = _s(j['info']) ?? '',
      slug = _s(j['slug']),
      n = _i(j['n']),
      soglia = _i(j['soglia']);

  final String livello, nome, titolo, stato, info;
  final String? slug;
  final int n, soglia;

  bool get origine => livello == 'origine';

  static List<Tappa> elenco(Object? j) => (j as List? ?? []).map((t) => Tappa(t as Map<String, dynamic>)).toList();
}

class AnteprimaLink {
  AnteprimaLink(Map<String, dynamic> j)
    : url = _s(j['url']) ?? '',
      titolo = _s(j['titolo']),
      descrizione = _s(j['descrizione']),
      immagine = _s(j['immagine']),
      sito = _s(j['sito']),
      forma = _s(j['forma']) ?? 'larga',
      inCoda = j['in_coda'] == true;

  final String url;
  final String? titolo, descrizione, immagine, sito;

  /// «larga»: foto grande sopra il testo; «quadra»: miniatura di fianco (foto verticali o piccole)
  final String forma;

  /// il link è scritto in fondo al post: col riquadro sotto non si ripete nel testo
  final bool inCoda;

  String togliDa(String testo) {
    if (!inCoda) return testo;
    var t = testo.trimRight();
    while (t.isNotEmpty && '.,;:!?)»”\''.contains(t[t.length - 1])) {
      t = t.substring(0, t.length - 1);
    }
    return t.endsWith(url) ? t.substring(0, t.length - url.length).trimRight() : testo;
  }
}

class CommentoBreve {
  CommentoBreve(Map<String, dynamic> j)
    : id = _i(j['id']),
      testo = _s(j['testo']) ?? '',
      quando = _s(j['quando']) ?? '',
      autore = Faccia(j['autore'] as Map<String, dynamic>),
      likes = _i(j['likes']);

  final int id, likes;
  final String testo, quando;
  final Faccia autore;
}

class Post {
  Post(Map<String, dynamic> j)
    : id = _i(j['id']),
      tipo = _s(j['tipo']) ?? 'post',
      testo = _conMenzioni(j['menzioni'], _s(j['testo']) ?? ''),
      quando = _s(j['quando']) ?? '',
      autore = Faccia(j['autore'] as Map<String, dynamic>),
      quartiere = j['quartiere'] is Map ? QuartiereBreve(j['quartiere'] as Map<String, dynamic>) : null,
      daComune = j['da_comune'] == true,
      immagine = _s(j['immagine']),
      sfocata = j['sfocata'] == true,
      reazioni = Reazioni(j['reazioni'] as Map<String, dynamic>),
      commenti = _i(j['commenti']),
      condivisioni = _i(j['condivisioni']),
      anteprima = (j['anteprima'] as List? ?? []).map((c) => CommentoBreve(c as Map<String, dynamic>)).toList(),
      portate = (j['portate'] as List? ?? []).map((p) => Portata(p as Map<String, dynamic>)).toList(),
      citta = j['citta'] == true,
      area = j['area'] == true,
      tutti = j['tutti'] == true,
      rilanci = _i(j['rilanci']),
      mioRilancio = j['mio_rilancio'] == true,
      mieiTamtam = (j['miei_tamtam'] as List? ?? []).map((e) => '$e').toList(),
      soglia = _i(j['soglia']),
      tappe = Tappa.elenco(j['tappe']),
      senzaTamtam = j['senza_tamtam'] == true,
      link = j['link'] is Map ? AnteprimaLink(j['link'] as Map<String, dynamic>) : null,
      candidatura = j['candidatura'] is Map ? j['candidatura'] as Map<String, dynamic> : null,
      attivita = j['attivita'] is Map ? Attivita(j['attivita'] as Map<String, dynamic>) : null,
      sondaggio = j['sondaggio'] is Map ? Sondaggio(j['sondaggio'] as Map<String, dynamic>) : null,
      appuntamento = j['appuntamento'] is Map ? Appuntamento(j['appuntamento'] as Map<String, dynamic>) : null,
      nascosto = _s(j['nascosto']),
      segnalato = j['segnalato'] == true,
      puoModificare = (j['puo'] as Map?)?['modifica'] == true,
      puoEliminare = (j['puo'] as Map?)?['elimina'] == true,
      puoSegnalare = (j['puo'] as Map?)?['segnala'] == true,
      puoTamtam = (j['puo'] as Map?)?['tamtam'] == true,
      url = _s(j['url']) ?? '/';

  final int id;
  final String tipo, quando, url;
  String testo;
  final Faccia autore;
  final QuartiereBreve? quartiere;
  final bool daComune, sfocata, area, tutti, puoModificare, puoEliminare, puoTamtam;

  /// Post degli account triburba e triburba-ai: niente bottone Tam-tam.
  final bool senzaTamtam;
  bool citta;
  final String? immagine, nascosto;
  final Reazioni reazioni;
  int commenti;

  /// Persone che hanno condiviso il post (chi condivide più volte conta una volta).
  int condivisioni;
  final List<CommentoBreve> anteprima;

  /// Tam-tam fatti da me, che posso ritirare: «c:1», «q:12», «m:7».
  final List<String> mieiTamtam;
  final List<Portata> portate;
  int rilanci, soglia;

  /// Tappe del tam-tam: cambiano dopo un rilancio o un ritiro (le manda il sito).
  List<Tappa> tappe;
  bool mioRilancio, segnalato, puoSegnalare;
  AnteprimaLink? link;
  final Map<String, dynamic>? candidatura;

  /// Attività o sondaggio: cambiano dopo «Ci sarò» o un voto (si rilegge il post).
  Attivita? attivita;
  Sondaggio? sondaggio;

  /// Appuntamento di triburba-ai (notizie del territorio): cambia dopo «Ci sono».
  Appuntamento? appuntamento;
}

/// Un appuntamento pubblicato da triburba-ai: chi ci sarà e il bottone «Ci sono» (promemoria il giorno prima).
class Appuntamento {
  Appuntamento(Map<String, dynamic> j)
    : quando = _s(j['quando_testo']) ?? '',
      luogo = _s(j['luogo']),
      n = _i(j['n']),
      ciSono = j['ci_sono'] == true,
      aperta = j['aperta'] == true,
      facce = (j['facce'] as List? ?? []).map((f) => Faccia(f as Map<String, dynamic>)).toList();

  final String quando;
  final String? luogo;
  final int n;
  final bool ciSono, aperta;
  final List<Faccia> facce;
}

/// Un'attività: parte solo se entro la data limite confermano almeno [minimo] persone.
class Attivita {
  Attivita(Map<String, dynamic> j)
    : quando = _s(j['quando_testo']) ?? '',
      luogo = _s(j['luogo']),
      minimo = _i(j['minimo']),
      scadenza = _s(j['scadenza_testo']) ?? '',
      stato = _s(j['stato']) ?? 'raccolta',
      passata = j['passata'] == true,
      n = _i(j['n']),
      ciSono = j['ci_sono'] == true,
      aperta = j['aperta'] == true,
      facce = (j['facce'] as List? ?? []).map((f) => Faccia(f as Map<String, dynamic>)).toList();

  final String quando, scadenza, stato;
  final String? luogo;
  final int minimo, n;
  final bool passata, ciSono, aperta;
  final List<Faccia> facce;
}

class OpzioneSondaggio {
  OpzioneSondaggio(Map<String, dynamic> j)
    : id = _i(j['id']),
      testo = _s(j['testo']) ?? '',
      voti = j['voti'] == null ? null : _i(j['voti']),
      mia = j['mia'] == true;

  final int id;
  final String testo;

  /// null finché non si vedono i risultati (prima di votare)
  final int? voti;
  final bool mia;
}

class Sondaggio {
  Sondaggio(Map<String, dynamic> j)
    : opzioni = (j['opzioni'] as List? ?? []).map((o) => OpzioneSondaggio(o as Map<String, dynamic>)).toList(),
      votanti = _i(j['votanti']),
      multi = j['multi'] == true,
      soloResidenti = j['solo_residenti'] == true,
      chiude = _s(j['chiude_testo']),
      chiuso = j['chiuso'] == true,
      votato = j['votato'] == true,
      risultati = j['risultati'] == true,
      puo = j['puo'] == true,
      motivo = _s(j['motivo']);

  final List<OpzioneSondaggio> opzioni;
  final int votanti;
  final bool multi, soloResidenti, chiuso, votato, risultati, puo;
  final String? chiude, motivo;
}

class Pagina {
  Pagina(Map<String, dynamic> j)
    : post = (j['post'] as List).map((p) => Post(p as Map<String, dynamic>)).toList(),
      altri = j['altri'] == true,
      notifiche = j['notifiche'] == null ? null : _i(j['notifiche']);

  final List<Post> post;
  final bool altri;
  final int? notifiche;
}

class Commento {
  Commento(Map<String, dynamic> j)
    : id = _i(j['id']),
      padre = j['parent_id'] == null ? null : _i(j['parent_id']),
      testo = _conMenzioni(j['menzioni'], _s(j['content']) ?? ''),
      creato = DateTime.tryParse(_s(j['created_at']) ?? ''),
      username = _s(j['username']) ?? '',
      nome = _s(j['nome']) ?? '',
      avatar = _s(j['avatar']),
      likes = _i(j['likes']),
      mia = _s(j['mia']),
      top = _l(j['top']),
      autoreDelPost = j['autore'] == true,
      mio = j['mio'] == true,
      puoEliminare = j['elimina'] == true,
      nascosto = j['nascosto'] == true,
      modificato = j['modificato'] == true,
      bot = j['bot'] == true,
      stemma = j['stemma'] is Map ? Stemma(j['stemma'] as Map<String, dynamic>) : null;

  /// Dopo «Modifica»: il testo nuovo che ha salvato il server.
  void aggiorna(Map<String, dynamic> j) {
    testo = _conMenzioni(j['menzioni'], _s(j['content']) ?? testo);
    modificato = true;
  }

  final int id;
  final int? padre;
  String testo;
  bool modificato;
  final String username, nome;
  final DateTime? creato;
  final String? avatar;
  int likes;
  String? mia;
  List<String> top;
  final bool autoreDelPost, mio, puoEliminare, nascosto, bot;
  final Stemma? stemma;
}

class Notifica {
  Notifica(Map<String, dynamic> j)
    : id = _i(j['id']),
      tipo = _s(j['tipo']) ?? '',
      icona = _s(j['icona']) ?? 'bell',
      frase = _s(j['frase']) ?? '',
      chi = j['chi'] is Map ? Faccia(j['chi'] as Map<String, dynamic>) : null,
      testo = _s(j['testo']) ?? '',
      quando = _s(j['quando']) ?? '',
      letta = j['letta'] == true,
      vai = (j['vai'] as Map?)?.cast<String, dynamic>() ?? const {};

  final int id;
  final String tipo, icona, frase, testo, quando;
  final Faccia? chi;
  bool letta;
  final Map<String, dynamic> vai;
}

/// La persona che usa l'app, con permessi e impostazioni del sito.
class Io {
  Io(this.j);

  final Map<String, dynamic> j;

  Map<String, dynamic> get _u => j['utente'] as Map<String, dynamic>;
  Faccia get faccia => Faccia(_u);
  int get id => _i(_u['id']);
  String get username => _s(_u['username']) ?? '';
  String get nome => _s(_u['nome']) ?? username;
  String? get bio => _s(_u['bio']);
  String? get lavoro => _s(_u['lavoro']);
  String? get dataNascita => _s(_u['data_nascita']);
  bool get compleannoPubblico => _u['compleanno_pubblico'] == true;
  String? get luogo => _s(_u['luogo']);
  String? get sitoWeb => _s(_u['sito']);
  String? get copertina => _s(_u['copertina']);
  String get email => _s(_u['email']) ?? '';
  bool get emailConfermata => _u['email_confermata'] != false;
  String get ruolo => _s(_u['ruolo']) ?? 'user';

  Map<String, dynamic>? get casa => j['casa'] as Map<String, dynamic>?;

  /// Zona scelta all'iscrizione e non ancora accesa (titolo, testo, nome, fuori): il quartiere non si chiede più.
  Map<String, dynamic>? get zonaAttesa => j['zona_attesa'] as Map<String, dynamic>?;
  String? get residenza => _s(j['residenza']);
  int get giorniCambio => _i(j['giorni_cambio']);
  int get garanzieMin => j['garanzie_min'] == null ? 2 : _i(j['garanzie_min']);

  /// Guida dei nuovi iscritti (benvenuto e Primi passi); null se il sito non la manda.
  Guida? get guida => j['guida'] is Map ? Guida((j['guida'] as Map).cast<String, dynamic>()) : null;

  /// Persone minime per un'attività (chi propone può chiederne di più).
  int get attivitaMin => j['attivita_min'] == null ? 3 : _i(j['attivita_min']);

  /// «tre vicini» (con la soglia vera del sito)
  String get viciniGaranti {
    const l = {1: 'un vicino', 2: 'due vicini', 3: 'tre vicini', 4: 'quattro vicini', 5: 'cinque vicini'};
    return l[garanzieMin] ?? '$garanzieMin vicini';
  }

  bool _puo(String k) => (j['puo'] as Map?)?[k] == true;
  bool get puoPubblicare => _puo('pubblicare');

  /// Scrivere sulla propria bacheca: chiunque abbia confermato l'email, anche chi non è ancora residente.
  bool get puoBacheca => _puo('bacheca');
  bool get puoCommentare => _puo('commentare');
  bool get residente => _puo('residente');
  bool get admin => _puo('admin');
  bool get superadmin => _puo('superadmin');

  /// Nome della stanza vocale del quartiere (deciso dal server, oggi «Falò»).
  String get meetNome => _s(j['meet_nome']) ?? 'Falò';

  /// Tema scelto (salvato sull'account, uguale sul sito); null = mai scelto.
  String? get tema => _s(j['tema']);
  bool get fotoPost => _puo('foto');

  int get maxPost => _i((j['limiti'] as Map?)?['post']);
  int get maxCommento => _i((j['limiti'] as Map?)?['commento']);
  int get notifiche => _i(j['notifiche']);
  int get messaggi => _i(j['messaggi']);
  Map<String, dynamic> get conti => (j['conti'] as Map?)?.cast<String, dynamic>() ?? const {};

  List<(String, String)> get schede => (j['schede'] as List? ?? []).map((s) => ('${(s as Map)['id']}', '${s['nome']}')).toList();

  Map<String, String> get tamtam => (j['tamtam'] as Map? ?? {}).map((k, v) => MapEntry('$k', '$v'));
  Map<String, String> get reazioni => (j['reazioni'] as Map? ?? {}).map((k, v) => MapEntry('$k', '$v'));
  List<String> get motivi => _l(j['motivi']);
}

class DatiIscrizione {
  DatiIscrizione(Map<String, dynamic> j)
    : gruppi = (j['gruppi'] as List)
          .map(
            (g) => (
              '${(g as Map)['nome']}',
              (g['quartieri'] as List).map((q) => ('${(q as Map)['id']}', '${q['nome']}', '${q['colore']}')).toList(),
              // città divisa in quartieri (28/11/2026: Napoli, Salerno, Caserta, Avellino, Benevento…); i server vecchi mandano solo «napoli»
              g['citta_quartieri'] == true || g['napoli'] == true || '${g['nome']}'.startsWith('Napoli · '),
              _s(g['citta']) ?? (g['napoli'] == true || '${g['nome']}'.startsWith('Napoli · ') ? 'Napoli' : ''),
            ),
          )
          .toList(),
      spenti = (j['spenti'] as List).map((c) => (_s((c as Map)['chiave']) ?? 'c${c['id']}', '${c['nome']}', _i(c['richieste']))).toList(),
      soglia = _i(j['soglia']);

  /// (nome del gruppo, [(id, nome, colore)], è un gruppo di quartieri di una città, nome della città)
  final List<(String, List<(String, String, String)>, bool, String)> gruppi;

  /// Le città divise in quartieri, nell'ordine del server (Napoli per prima).
  List<String> get cittaConQuartieri => {for (final g in gruppi) if (g.$3 && g.$4.isNotEmpty) g.$4}.toList();

  /// (chiave `c12` comune o `q34` quartiere di Napoli, nome, richieste)
  final List<(String, String, int)> spenti;
  final int soglia;
}

class QuartiereMappa {
  QuartiereMappa(Map<String, dynamic> j)
    : id = _i(j['id']),
      nome = _s(j['nome']) ?? '',
      slug = _s(j['slug']) ?? '',
      colore = _s(j['colore']) ?? '#e0663a',
      residenti = _i(j['residenti']),
      post = _i(j['post']),
      citta = _s(j['citta']) ?? '',
      cittaQuartieri = j['citta_quartieri'] == true || (j['citta_quartieri'] == null && _s(j['citta']) == 'Napoli'),
      stemma = _s(j['stemma']),
      copertina = _s(j['copertina']),
      forma = _s(j['forma']),
      box = (j['box'] as List?)?.map((e) => (e as num).toDouble()).toList(),
      centro = (j['centro'] as List?)?.map((e) => (e as num).toDouble()).toList();

  final int id, residenti, post;
  final String nome, slug, colore, citta;

  /// Quartiere di una città divisa in quartieri (non un comune o un'isola).
  final bool cittaQuartieri;
  final String? stemma, copertina, forma;
  final List<double>? box, centro;
}

class Mappa {
  Mappa(Map<String, dynamic> j)
    : gruppi = (j['gruppi'] as List)
          .map((g) => ('${(g as Map)['nome']}', (g['quartieri'] as List).map((q) => QuartiereMappa(q as Map<String, dynamic>)).toList()))
          .toList(),
      municipalita = (j['gruppi'] as List)
          .where((g) => _i((g as Map)['id']) > 0)
          .map((g) => (id: _i((g as Map)['id']), nome: '${g['nome']}'))
          .toList(),
      seguiti = (j['seguiti'] as List? ?? []).map(_i).toSet(),
      casa = j['casa'] == null ? null : _i(j['casa']),
      giorniCambio = _i(j['giorni_cambio']),
      spenti = (j['spenti'] as List? ?? [])
          .map(
            (c) => (
              chiave: _s((c as Map)['chiave']) ?? 'c${c['id']}',
              nome: '${c['nome']}',
              richieste: _i(c['richieste']),
              mia: c['mia'] == true,
              tua: c['tua'] == true, // scelta all'iscrizione: non si ritira
            ),
          )
          .toList(),
      sogliaApertura = _i(j['soglia_apertura']),
      crediti = _s(j['crediti']) ?? '',
      nebbia = (j['nebbia'] as List? ?? [])
          .map((z) => ZonaGrigia(z as Map<String, dynamic>))
          .where((z) => z.forma.isNotEmpty && z.box.length == 4)
          .toList(),
      regioni = (j['regioni'] as List? ?? [])
          .map((z) => ZonaGrigia(z as Map<String, dynamic>))
          .where((z) => z.forma.isNotEmpty && z.box.length == 4)
          .toList(),
      contorni = (j['citta_contorni'] as List? ?? [])
          .map((c) => (
                nome: '${(c as Map)['nome']}',
                forma: '${c['forma']}',
                centro: (c['centro'] as List? ?? []).map((e) => (e as num).toDouble()).toList(),
              ))
          .where((c) => c.forma.isNotEmpty && c.centro.length == 2)
          .toList();

  final List<(String, List<QuartiereMappa>)> gruppi;

  /// Municipalità di Napoli (il gruppo dei comuni ha id 0 e non c'è).
  final List<({int id, String nome})> municipalita;
  final Set<int> seguiti;
  final int? casa;
  final int giorniCambio, sogliaApertura;

  /// Comuni e quartieri di Napoli ancora spenti, da chiedere (chiave `c12` o `q34`).
  final List<({String chiave, String nome, int richieste, bool mia, bool tua})> spenti;
  final String crediti;

  /// Zone ancora spente (in grigio sulla mappa) e sagome delle regioni sotto, come sul web.
  final List<ZonaGrigia> nebbia, regioni;

  /// Città divise in quartieri (28/11/2026): contorno netto e nome sopra la città, come sul sito.
  final List<({String nome, String forma, List<double> centro})> contorni;

  List<QuartiereMappa> get tutti => [for (final g in gruppi) ...g.$2];
}

/// Una forma grigia della mappa: zona spenta (quartiere di Napoli o comune) o sagoma di una regione.
class ZonaGrigia {
  ZonaGrigia(Map<String, dynamic> j)
    : nome = _s(j['nome']) ?? '',
      forma = _s(j['forma']) ?? '',
      box = (j['box'] as List? ?? []).map((e) => (e as num).toDouble()).toList(),
      napoli = j['tipo'] == 'napoli' || j['tipo'] == 'quartiere', // quartiere di una città (grigio più chiaro dei comuni)
      dove = _s(j['dove']) ?? '',
      // si accende a poco a poco (28/11/2026): '' / 'fioco' / 'medio' col numero di richieste, nel colore della zona
      luce = _s(j['luce']) ?? '',
      richieste = _i(j['richieste']),
      colore = _s(j['colore']);

  final String nome, forma, dove, luce;
  final List<double> box;
  final bool napoli;
  final int richieste;
  final String? colore;
}

/// Un passo della carta «Primi passi»: si spunta da solo coi dati veri del sito.
class PassoGuida {
  PassoGuida(Map<String, dynamic> j)
    : chiave = _s(j['chiave']) ?? '',
      titolo = _s(j['titolo']) ?? '',
      testo = _s(j['testo']) ?? '',
      tasto = _s(j['tasto']) ?? '',
      fatto = j['fatto'] == true,
      bloccato = j['bloccato'] == true,
      conta = (j['conta'] as List?)?.map(_i).toList();

  final String chiave, titolo, testo, tasto;
  final bool fatto, bloccato;

  /// [fatte, servono] per le garanzie
  final List<int>? conta;
}

class Guida {
  Guida(Map<String, dynamic> j)
    : benvenuto = j['benvenuto'] == true,
      nascosta = j['nascosta'] == true,
      completa = j['completa'] == true,
      bio = j['bio'] == true,
      fatti = _i(j['fatti']),
      totale = _i(j['totale']),
      passi = (j['passi'] as List? ?? []).map((p) => PassoGuida((p as Map).cast<String, dynamic>())).toList();

  final bool benvenuto, nascosta, completa;

  /// Ha già scritto due righe su di sé (se no, il benvenuto ha la pagina «Presentati ai vicini»)
  final bool bio;
  final int fatti, totale;
  final List<PassoGuida> passi;
}

// ── Messaggi privati ──

/// Una chat nell'elenco (o una richiesta ricevuta)
class VoceChat {
  VoceChat(Map<String, dynamic> j)
    : id = _i(j['id']),
      persona = Faccia((j['persona'] as Map).cast<String, dynamic>()),
      anteprima = _s(j['anteprima']) ?? '',
      mio = j['mio'] == true,
      quando = _s(j['quando']) ?? '',
      nonLetti = _i(j['non_letti']),
      stato = _s(j['stato']) ?? 'attiva';

  final int id, nonLetti;
  final Faccia persona;
  final String anteprima, quando, stato;
  final bool mio;
}

class Messaggio {
  Messaggio(Map<String, dynamic> j)
    : id = _i(j['id']),
      mio = j['mio'] == true,
      testo = _s(j['testo']) ?? '',
      foto = _s(j['foto']),
      audio = _s(j['audio']),
      durata = _i(j['durata']),
      eliminato = j['eliminato'] == true,
      ora = _s(j['ora']) ?? '',
      giorno = _s(j['giorno']) ?? '';

  final int id;
  final bool mio;
  String testo;
  String? foto;

  /// Messaggio vocale (indirizzo privato) e durata in secondi
  String? audio;
  int durata;
  bool eliminato;
  final String ora, giorno;
}

/// Reazione con una emoji a un messaggio privato: quante persone (al massimo 2) e se c'è anche la mia
class ReazioneChat {
  ReazioneChat(Map<String, dynamic> j) : emoji = _s(j['emoji']) ?? '', n = _i(j['n']), mia = j['mia'] == true;
  final String emoji;
  final int n;
  final bool mia;

  static List<ReazioneChat> lista(dynamic v) =>
      (v is List ? v : const []).map((e) => ReazioneChat((e as Map).cast<String, dynamic>())).toList();

  /// { id messaggio: reazioni } (il sito manda [] quando non ce n'è nessuna)
  static Map<int, List<ReazioneChat>> mappa(dynamic v) => v is Map
      ? {for (final e in v.entries) _i(e.key): lista(e.value)}
      : <int, List<ReazioneChat>>{};

  /// Per capire al volo se qualcosa è cambiato
  static String firma(Map<int, List<ReazioneChat>> m) =>
      (m.keys.toList()..sort()).map((k) => '$k:${m[k]!.map((r) => '${r.emoji}${r.n}${r.mia ? '*' : ''}').join(',')}').join(';');
}

/// Una chat aperta: persona, messaggi e cosa si può fare
class ChatAperta {
  ChatAperta(Map<String, dynamic> j)
    : convId = j['conv_id'] == null ? null : _i(j['conv_id']),
      persona = Faccia((j['persona'] as Map).cast<String, dynamic>()),
      stato = _s(j['stato']) ?? 'nuova',
      richiestaRicevuta = j['richiesta_ricevuta'] == true,
      puoScrivere = j['puo_scrivere'] == true,
      avviso = _s(j['avviso']) ?? '',
      fotoPermesse = j['foto_permesse'] == true,
      messaggi = (j['messaggi'] as List? ?? []).map((m) => Messaggio((m as Map).cast<String, dynamic>())).toList(),
      altriPrima = j['altri_prima'] == true,
      lettoAltro = _i(j['letto_altro']),
      arrivatoAltro = _i(j['arrivato_altro']),
      attivitaAltro = _s(j['attivita_altro']),
      reazioni = ReazioneChat.mappa(j['reazioni']),
      cambiati = (j['cambiati'] as List? ?? []).map((e) => (id: _i((e as Map)['id']), sparito: e['sparito'] == true)).toList();

  final int? convId;
  final Faccia persona;
  final String stato, avviso;
  final bool richiestaRicevuta, puoScrivere, fotoPermesse, altriPrima;
  final List<Messaggio> messaggi;
  final int lettoAltro;

  /// Ultimo mio messaggio arrivato all'altro (seconda spunta); letto = spunte arancio
  final int arrivatoAltro;

  /// Cosa sta facendo l'altro adesso: 'scrive', 'registra' o null
  final String? attivitaAltro;

  /// Reazioni con le emoji di tutta la chat
  final Map<int, List<ReazioneChat>> reazioni;

  /// Messaggi già a schermo eliminati da poco: sparito = ritirato (da togliere), altrimenti «Messaggio eliminato»
  final List<({int id, bool sparito})> cambiati;
}
