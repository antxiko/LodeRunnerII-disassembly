#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Lode Runner II'
EDITOR = 'Compile'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/LodeRunnerII-disassembly'
SHA1 = '4b04574b3b71958664ac730987c4c8ebedeba890'
TAM = 32768
CODIGO = 12369
DATOS = 20399
RUTINAS = 733
INSTRUCCIONES = 6243
COMENTARIOS = 2512


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Lode Runner II</em> es un juego de 1985, versi&oacute;n para MSX del Lode Runner de Doug Smith (Broderbund) para '
       'MSX. Todos los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y '
       'documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': "<em>Lode Runner II</em> is a 1985 MSX version of Doug Smith's Lode Runner (Broderbund) game for the MSX. All rights in "
       'the game remain with their holders. This is preservation, study and documentation work, and the image of the original is '
       'not distributed.'}

PORTADA = {'es': {'titulo': 'Lode Runner II - desensamblado comentado',
        'claim': 'Oro, escaleras y huecos que se cierran, con <b>editor de niveles</b>. Aqu&iacute; est&aacute;n <b>los 50 '
                 'niveles enteros</b>, con sus trampas a la vista, <b>un nombre escondido que sale con tres teclas</b> y una '
                 'firma con errata que el juego lleva dentro y no lee nadie: <b>COPMPILE</b>.',
        'ficha': ['versi&oacute;n para MSX, <b>1985</b>',
                  'de <b>Niitani, Ishimaru, Miyake, Ootani y Takimoto</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>4b04574b...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Lode Runner II - commented disassembly',
        'claim': 'Gold, ladders and holes that close, with <b>a level editor</b>. Here are <b>all 50 levels, whole</b>, with '
                 'their traps in plain sight, <b>a hidden name that appears with three keys</b> and a misspelt signature the '
                 'game carries and nobody reads: <b>COPMPILE</b>.',
        'ficha': ['MSX version, <b>1985</b>',
                  'by <b>Niitani, Ishimaru, Miyake, Ootani and Takimoto</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>4b04574b...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'keys, digging, traps and points',
   'teclas, cavar, trampas y puntos'),
  ('THE-LEVELS.html',
   'LOS-NIVELES.html',
   'The levels',
   'Los niveles',
   'all 50, whole, and who made them',
   'los 50, enteros, y qui&eacute;n los hizo'),
  ('THE-GUARDS.html',
   'LOS-GUARDIAS.html',
   'The guards',
   'Los guardias',
   'how they think and how to trap them',
   'c&oacute;mo piensan y c&oacute;mo se atrapan'),
  ('THE-EDITOR.html', 'EL-EDITOR.html', 'The editor', 'El editor', 'making your own levels', 'hacer tus propios niveles'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'six effects, in MP3', 'seis efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it says, translated, and who made it',
   'todo lo que dice, traducido, y qui&eacute;n lo hizo')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'NISHIMOTO, COPMPILE and free lives',
   'NISHIMOTO, COPMPILE y vidas gratis')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'logotipo.png'
