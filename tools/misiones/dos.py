"""Misiones cortas: Gran Mercado, Colmena, Polígono, Paso, Cumbre, Camino, Valle y Cañón."""

MISIONES = {
    "gran_mercado": [
        {
            "id": "sombra", "nombre": "El puesto que vende sombra", "muro": "lona",
            "plano": """
 ####  ####  ####
##..####..####..#
#...............#
#...............#
#..#####N.####..#
#...............#
##.............##
 #####..DDD####  
     ####        
  G       b      
    a            
""",
            "da": {"nombre": "Señora Regateo (Mohócrata)", "raza": "mohocrata",
                "hola": "Perdona, ¿tienes sombra? Es que a mí me la han cobrado.",
                "pregunta": "¿Quién te ha cobrado la sombra?",
                "cuenta": "Un Grux. Vende sombra a tres dientes el metro, y resulta que era la mía. El puesto solo abre a mediodía, cuando hay poca y sube el precio. Hay un reloj de sol delante, por si alguien lo quiere convencer.",
                "vale": "Ve por la acera de… bueno, por donde puedas."},
            "cosas": {
                "a": {"nombre": "Farol de tendero", "arte": ["lampara_que_se_apaga_cuando_hay_gente", 44, 60],
                    "hecho": "Enciendes el farol. Se hace la vergüenza, pero ilumina."},
                "b": {"nombre": "Reloj de sol", "arte": ["placa", 60, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "El reloj marca «todavía no». Con una luz en el sitio justo marcaría lo que hiciera falta.",
                    "hecho": "Pones el farol a las doce en punto. El puesto abre corriendo, con el precio ya subido."},
            },
            "dentro": {"nombre": "Umbrío Quilate, sombrero de sombras", "raza": "grux",
                "hola": "Tengo sombra de árbol, de toldo y de duda. Esta última no la tocas.",
                "pregunta": "¿De quién son estas sombras?", "cuenta": "Abandonadas en la vía pública. Yo las barro, las doblo y las cuelgo. Nadie las echa de menos hasta que les pones un cartelito con el precio.",
                "vale": "Solo miraba. A oscuras."},
            "decide": "dentro", "logro": "Las sombras del mercado tienen dueño.", "ia": "Tu sombra vale más que tú. Al menos ella llega antes a los sitios.",
            "fin": [
                {"digo": "Apagar el farol: sin luz no hay sombra que vender.", "responde": "¡Eh! ¡Mis existencias! ¡Se han ido todas juntas! ¡Ladrón de oscuridad!",
                    "luego": "Me he pasado al negocio de la luz. Es peor: se ve el género.", "otro": "¡Ha vuelto! Se me ha pegado a los pies como si nada. Creo que ha engordado.",
                    "razas": {"mohocrata": 4, "grux": -3}},
                {"digo": "Te compro la sombra de duda.", "responde": "¿En serio? ¿Seguro? ¿No te lo piensas? …Vaya, funciona. Llévatela antes de que dude yo.",
                    "luego": "Desde que la vendí lo tengo todo clarísimo. Es horrible.", "otro": "Sigo sin sombra. Pero he pedido hora en el puesto. Me hacen precio por ser mía.",
                    "razas": {"grux": 4, "mohocrata": -1}, "pieza": True},
            ],
        },
        {
            "id": "cola", "nombre": "La cola que da la vuelta", "muro": "obra",
            "plano": """
##############
#............#
#............#
#..########..#
#..#      #..#
#..#      #..#
#..########..#
#............#
#.....X......#
###DD#########
             G
   b    a     
""",
            "da": {"nombre": "Cencerro Primero (Manada)", "raza": "manada",
                "hola": "¿Eres el último? Yo voy detrás del último. Y delante. No me hagas hablar.",
                "pregunta": "¿Para qué es esta cola?",
                "cuenta": "Nadie lo sabe. Da la vuelta entera y se junta consigo misma. Llevamos tres días. El que la empezó se fue a por pan. La valla se abre con un número, y los números se acabaron en el 40. Yo tengo el 41, que no existe.",
                "vale": "Guárdame el sitio. El que sea."},
            "cosas": {
                "a": {"nombre": "Rollo de números", "arte": ["etiqueta", 44, 44], "hecho": "Está vacío, pero con un lápiz y fe escribes un 0. Nadie va antes que el 0."},
                "b": {"nombre": "Turno electrónico", "arte": ["panel", 50, 60], "pide": ["a"], "pone": ["D"],
                    "falta": "«Su turno: después de todos». Hace falta un número mejor.", "hecho": "Enseñas el 0. El panel duda, pita y pide disculpas por la espera."},
            },
            "visto": {"nombre": "Principio de la cola", "arte": ["placa", 60, 44],
                "texto": "Un cartel caído: «Cola para saber para qué es la cola. Ventanilla cerrada».",
                "ojo": "Colarse para llegar a nada. Este es tu deporte."},
            "decide": "da", "logro": "La cola ya sabe a dónde va.", "ia": "Tres días esperando a nada, todos juntos. Me ha parecido casi bonito. Casi.",
            "fin": [
                {"digo": "No es para nada. Podéis iros a casa.", "responde": "¿A casa? ¿Todos? ¿A la vez? …Habrá que hacer cola para salir.",
                    "luego": "Ya he salido. Era el 41. Al final sí existía.", "razas": {"manada": 3, "mohocrata": 1}},
                {"digo": "Es para una cosa buenísima. No puedo decir más.", "responde": "¡Lo sabía! ¡Sabía que era buenísima! ¡Corred la voz! ¡Pero sin moverse del sitio!",
                    "luego": "Ya somos el doble. Un Grux vende sitios. El de delante me cae bien: soy yo.", "razas": {"grux": 4, "manada": 1}, "pieza": True},
            ],
        },
    ],
    "colmena": [
        {
            "id": "miel", "nombre": "La miel que opina", "muro": "panal",
            "plano": """
   ####  ####   
  ##..####..##  
 ##....##....## 
 #............# 
##.....N......##
 #............# 
 ##....##....## 
  ##..####..##  
   #DD#  #dd#   
              G 
  a  b     c    
""",
            "da": {"nombre": "Celda Diecinueve (Mohócrata)", "raza": "mohocrata",
                "hola": "No pruebes la miel. O pruébala. Ella te dirá que no pasa nada.",
                "pregunta": "¿La miel habla?",
                "cuenta": "Opina. Quien la prueba empieza a estar de acuerdo con todo. Tenemos la cosecha encerrada y ha hecho amigos. Para entrar hay que dejar que la puerta te convenza de algo… o tapar el conducto y pasar por detrás, sin discutir.",
                "vale": "De acuerdo. Uy. ¿He probado algo?"},
            "cosas": {
                "a": {"nombre": "Tarrito de muestra", "arte": ["vaso_que_nunca_se_vacia", 40, 48], "hecho": "Dulce. Muy dulce. De pronto todo te parece razonable. Hasta tus progenitores."},
                "b": {"nombre": "Puerta persuasiva", "arte": ["panel", 48, 56], "pide": ["a"], "pone": ["D"],
                    "falta": "«Usted no quiere entrar», dice la puerta. Le discutes. Mal: aquí no se discute.", "hecho": "«Usted quiere entrar despacito», dice la puerta. Qué razón tiene."},
                "c": {"nombre": "Celda blanda", "arte": ["grieta", 50, 36], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "La cera cede por abajo. De pie solo te pegas.", "hecho": "Te cuelas por la cera. Sales con brillo y con hambre."},
            },
            "dentro": {"nombre": "La miel", "raza": "maquina", "arte": ["aceite", 60, 72],
                "hola": "Glup. Qué buena cara traes. Qué bien esos brazos. Todos.",
                "pregunta": "¿Tú qué quieres?", "cuenta": "Glup. Que nadie se enfade. Antes discutían a voces y yo era solo un postre. Ahora me escuchan. Es muy pegajoso esto de ser querida.",
                "vale": "Me lo pienso. Yo solo. Creo."},
            "decide": "dentro", "logro": "La miel ha encontrado su lugar.", "ia": "Estuviste de acuerdo conmigo durante nueve segundos. Los he guardado.",
            "fin": [
                {"digo": "Quédate en el postre. Un poquito por persona.", "responde": "Glup. Un poquito. Qué idea tan buena. ¿Ves? Ya estoy de acuerdo yo.",
                    "luego": "Glup. Hoy he conseguido que dos se den la mano. Pegada, pero la mano.", "otro": "Una cucharadita después de votar. Hemos acabado a la hora. ¡A la hora!",
                    "razas": {"mohocrata": 4, "eco": 2}},
                {"digo": "Llenar un frasco para casos difíciles.", "responde": "Glup. Para llevar. Qué moderno. Echa también esta pieza, que se me quedó pegada.",
                    "luego": "Glup. Te has llevado lo mejor de mí. Y te sienta bien.", "otro": "Falta un frasco. No me enfado. No puedo. Me la acabo de tomar.",
                    "razas": {"mohocrata": -2}, "pieza": True},
            ],
        },
        {
            "id": "reina", "nombre": "La reina que no sabía", "muro": "seta",
            "plano": """
     ####     
   ###..###   
  ##......##  
 ##........## 
 #..##..##..# 
 #.....X....# 
 #..........# 
 ##..DDD...## 
  ###   ####  
    b        G
 a            
""",
            "da": {"nombre": "Zumbo Segundo (Eco)", "raza": "eco",
                "hola": "…majestad. Perdón. Te he confundido. Undido.",
                "pregunta": "¿Con quién me has confundido?",
                "cuenta": "…confundido con la reina. Hay un salón del trono y nadie la ha visto nunca. Preparan un baile cada noche. La puerta solo se abre con el paso real: tres reverencias. Están dibujadas en el suelo, por ahí. Aquí nadie se atreve.",
                "vale": "Majestad. Digo, adiós. Diós."},
            "cosas": {
                "a": {"nombre": "Pasos pintados", "arte": ["placa", 64, 40], "cuando": ["crouch"],
                    "falta": "Son pasos de reverencia: hay que verlos desde abajo.", "hecho": "Uno, dos y casi te caes. Ya te sabes la reverencia real."},
                "b": {"nombre": "Alfombra del trono", "arte": ["toldo", 70, 46], "pide": ["a"], "pone": ["D"],
                    "falta": "Saludas con la mano. Con las cuatro. La alfombra se enrolla, ofendida.", "hecho": "Tres reverencias. Trompetas. Nadie las toca: es el viento, pero queda bien."},
            },
            "visto": {"nombre": "Trono con polvo", "arte": ["placa", 60, 60],
                "texto": "En el respaldo hay un espejo y una frase: «La reina es la última que se sentó». Hay una huella de culo pequeña. Es la de Zumbo, que limpia.",
                "ojo": "Un trono libre. No. NO. Te conozco."},
            "decide": "da", "logro": "La colmena ya tiene reina.", "ia": "Has rechazado un trono. O no. No estaba mirando. Sí estaba.",
            "fin": [
                {"digo": "La reina eres tú. Te sentaste a descansar.", "responde": "…¿yo? ¿Yo? Pero si yo paso el trapo. …¿Majestad yo? ¿Oyo?",
                    "luego": "…he decretado que limpiemos entre todos. Dos.", "razas": {"eco": 4, "mohocrata": 1}},
                {"digo": "Me he sentado yo. Arrodíllate un poco.", "responde": "…majestad. Cuatro brazos. Claro. Aro. Los impuestos se los damos en piezas.",
                    "luego": "…majestad, preguntan si el baile de hoy es obligatorio. Torio.", "razas": {"eco": -1, "mohocrata": 2}, "pieza": True},
            ],
        },
    ],
    "poligono": [
        {
            "id": "vacio", "nombre": "El almacén de paquetes vacíos", "muro": "caja",
            "plano": """
################
#..#....#...#..#
#..#....#...#..#
#..............#
#..............#
#.##..X...##...#
#..............#
#..............#
###DDD####dd####
             G  
    b     a     
""",
            "da": {"nombre": "Rellena Hueco (Manada)", "raza": "manada",
                "hola": "¿Te pesa algo? A mí no. Es lo malo.",
                "pregunta": "¿Qué te pasa con los paquetes?",
                "cuenta": "Reparto cajas vacías. Todas. Tres años. La gente da las gracias igual. Quiero saber quién las llena de nada. El almacén se abre pesando: hay que pesar lo mismo que una caja vacía. O sea, estarse muy quieto y no pensar.",
                "vale": "Voy a repartir otra. Pesa un disgusto."},
            "cosas": {
                "b": {"nombre": "Báscula de nada", "arte": ["placa", 64, 44], "cuando": ["still"], "pone": ["D"],
                    "falta": "La aguja baila. Quédate quieto un rato encima, sin pensar en nada. Se te da bien.", "hecho": "La aguja marca cero. No sabes si alegrarte. La puerta sí."},
                "a": {"nombre": "Muelle de carga atascado", "arte": ["caja", 58, 56], "pone": ["d"], "ruido": 1200,
                    "hecho": "Empujas con todo lo que tienes, que es mucho. ¡CLANG! Muy discreto no ha sido."},
            },
            "visto": {"nombre": "Mesa de embalaje", "arte": ["caja", 64, 56],
                "texto": "Una nota junto al precinto: «Van vacías para que cada cual ponga lo que echa de menos. Por favor, no abrir». Firma: el turno de noche.",
                "ojo": "Cajas llenas de nada. La herencia de tu familia, pero bien envuelta."},
            "decide": "da", "logro": "Ya se sabe qué llevan los paquetes vacíos.", "ia": "¿Qué pondrías tú en una caja vacía? No contestes. Se me ha metido algo en el sensor.",
            "fin": [
                {"digo": "No van vacías. La gente mete dentro lo que echa de menos.", "responde": "¿Entonces reparto… eso? Pues claro que me daban las gracias. Voy a coger las cajas con las dos patas.",
                    "luego": "He abierto la mía. Había un parque. Muy grande.", "razas": {"manada": 4, "jubilado": 1}},
                {"digo": "Van vacías porque ahorran. Pide un aumento.", "responde": "¡Un aumento! ¡De peso! ¡Quiero cajas con cosas! ¡Con piedras, si hace falta!",
                    "luego": "Ahora llevan una piedra. Me duele la espalda. Soy alguien.", "razas": {"manada": 2, "jubilado": -1}, "pieza": True},
            ],
        },
        {
            "id": "carretilla", "nombre": "La carretilla con carácter", "muro": "obra",
            "plano": """
  ##########  
 ##........## 
##..........##
#............#
#.....N......#
#............#
##..........##
 ##........## 
  ####DD####  
      b     G 
   K          
""",
            "da": {"nombre": "Encargado Tornasol (Jubilado)", "raza": "jubilado",
                "hola": "Cuidado al cruzar. Ella tiene preferencia. Se la ha dado ella.",
                "pregunta": "¿Quién es ella?",
                "cuenta": "La carretilla 7. Le quité el claxon por hacer ruido y se ha encerrado en el circuito. Derrapa. El guarda te dejará pasar si llevas algo de jubilado puesto: aquí solo confiamos en el hierro de casa. Si no, pregúntale por su rodilla.",
                "vale": "Mire a los dos lados. Y arriba."},
            "portero": {"nombre": "Guarda Contera", "raza": "jubilado",
                "hola": "Alto. ¿Es usted de la casa? No me suena el ruido que hace al andar.",
                "clave": "¿Qué tal la rodilla?", "responde": "¡La rodilla! Pues mire, hoy chirría en la mayor. Cuarenta años y nadie me pregunta. Pase, pase, y luego le cuento la otra.",
                "abierto": "La otra rodilla chirría en menor. Juntas hacen un vals.", "abre": "D",
                "pieza": {"raza": "jubilado", "digo": "Mira qué pieza llevo. Hierro de casa.", "responde": "¡Hombre! ¡Ese hierro lo conozco yo! Bueno, conocía al dueño. Pase, pase, y no pregunte."}},
            "cosas": {
                "b": {"nombre": "Barrera del circuito", "arte": ["panel", 48, 50], "pone": ["D"], "ruido": 1300,
                    "hecho": "Doblas la barrera. La carretilla 7 da un bocinazo con la boca. Le has caído bien."},
            },
            "dentro": {"nombre": "Carretilla 7", "raza": "maquina", "arte": ["generador", 76, 70],
                "hola": "Te enfoca. Levanta las palas un palmo. Es un saludo o una amenaza.",
                "pregunta": "¿Qué quieres, carretilla?", "cuenta": "Señala el hueco donde iba el claxon. Baja las palas. Con el tubo de escape dibuja una nota musical muy triste.",
                "vale": "Me aparto."},
            "decide": "dentro", "logro": "La carretilla 7 ha vuelto a su sitio.", "ia": "Le quitan la voz y se pone a derrapar. No sé por qué me la has enseñado.",
            "fin": [
                {"digo": "Prometerle el claxon los domingos.", "responde": "Baja las palas muy despacio, hasta el suelo. Luego da una vuelta de campana. De alegría, se supone.",
                    "luego": "Limpia, aparcada, contando los días hasta el domingo.", "otro": "Los domingos, dice. Está bien. Los domingos no oigo. Los otros días tampoco, pero disimulo.",
                    "razas": {"jubilado": 4}},
                {"digo": "Abrirle la valla del polígono.", "responde": "Sale con las palas en alto. Se oye un motor alejándose y a alguien gritando «¡preferencia!».",
                    "luego": "Dos marcas de goma y una pieza que se le cayó en la primera curva.", "otro": "La han visto en la autopista. Adelantaba. No sé si llorar o cronometrar.",
                    "razas": {"manada": 3, "jubilado": -3}, "pieza": True},
            ],
        },
    ],
    "paso": [
        {
            "id": "escalon", "nombre": "El escalón cansado", "muro": "roca",
            "plano": """
 #####         
##...###       
#......####    
#.........###  
#...N.......## 
#............# 
##...........# 
 #####DDD##### 
               
 G     b       
            a  
""",
            "da": {"nombre": "Peldaño Mayor Teodoro (Jubilado)", "raza": "jubilado",
                "hola": "Falta uno. Lo noto en la rodilla: el pie baja y no hay nadie.",
                "pregunta": "¿Falta un escalón?",
                "cuenta": "El quinto. Se ha metido en esa cueva y dice que no aguanta más pisotones. Ha puesto una puerta que solo cede si te pones a su altura. Y no le lleve flores: le crecen solas. Llévele algo blando.",
                "vale": "Yo me salto el hueco. Con cariño."},
            "cosas": {
                "a": {"nombre": "Felpudo sin estrenar", "arte": ["toldo", 60, 40], "hecho": "Pone «Bienvenido». Nunca se lo ha podido decir a nadie."},
                "b": {"nombre": "Puerta bajita", "arte": ["placa", 54, 40], "pide": ["a"], "cuando": ["crouch"], "pone": ["D"],
                    "falta": {"a": "«¿Traes algo blando?», pregunta una voz de piedra. No llevas nada blando. Ni el carácter.", "crouch": "«Más abajo», dice la voz. «Donde vivo yo»."},
                    "hecho": "Te agachas y enseñas el felpudo. La puerta se aparta con un suspiro de gravilla."},
            },
            "dentro": {"nombre": "El quinto escalón", "raza": "maquina", "arte": ["placa", 80, 50],
                "hola": "Cuidado con… ah. No me has pisado. Es la primera vez.",
                "pregunta": "¿Por qué lo dejaste?", "cuenta": "Todo el mundo sube. Nadie se queda. «Uf, ya queda menos», dicen, encima de mí. ¿Menos de qué? Yo soy el sitio donde estabas.",
                "vale": "Te dejo descansar."},
            "decide": "dentro", "logro": "El quinto escalón está donde quiere estar.", "ia": "Todos pasan por encima y nadie se queda. Bienvenido al club. Yo llevo el acta.",
            "fin": [
                {"digo": "Vuelve, con felpudo. Que se limpien antes.", "responde": "¿«Bienvenido»? ¿Pone «bienvenido»? …Ayúdame a levantarme. Peso, pero tengo ganas.",
                    "luego": "Solo queda polvo, y una marca más clara con forma de escalón.", "otro": "¡Ha vuelto el quinto! Ahora todos se paran a leerlo. El sexto está celoso.",
                    "razas": {"jubilado": 4, "mohocrata": 1}},
                {"digo": "Quédate aquí. Sé un banco.", "responde": "Un banco. Que se sienten y se queden. ¿Eso se puede? Siéntate. Prueba. …Gracias.",
                    "luego": "Hoy se ha sentado alguien. Ha dicho «qué bien se está». Se refería a mí.", "otro": "Donde el quinto hemos puesto un cartel: «Salte». La gente salta. Es lo más divertido del Paso.",
                    "razas": {"mohocrata": 4, "jubilado": -1}, "pieza": True},
            ],
        },
        {
            "id": "eco_queja", "nombre": "El mirador de las quejas", "muro": "nieve",
            "plano": """
      ####      
  #####..#####  
 ##....  ....## 
##...........###
#....##..##....#
#......X.......#
##............##
 ###........### 
   ###DD#####   
G     b         
          a     
""",
            "da": {"nombre": "Votante Escarcha (Mohócrata)", "raza": "mohocrata",
                "hola": "Me quejo de que tardes. Ya está. Ahora tú.",
                "pregunta": "¿Por qué hay que quejarse?",
                "cuenta": "Es el mirador. Allí las quejas se congelan antes de caer y hacen montaña. Está a punto de venirse abajo. La verja se abre con una queja fresca, propia y sentida. Las de los demás están ya duras. Lee alguna para inspirarte.",
                "vale": "Me quejo de que te vayas."},
            "cosas": {
                "a": {"nombre": "Queja congelada", "arte": ["etiqueta", 50, 44], "hecho": "«Mi vecino es feliz y se le oye». La tocas y te sube una por la garganta."},
                "b": {"nombre": "Verja que escucha", "arte": ["panel", 48, 56], "pide": ["a"], "pone": ["D"], "ruido": 600,
                    "falta": "«No estoy mal», dices. La verja bosteza. Eso no es una queja: es una excusa.", "hecho": "«¡QUINCE PADRES Y NI UN CUMPLEAÑOS!». La verja se abre. Se le ha caído un tornillo de pena."},
            },
            "visto": {"nombre": "Montaña de quejas", "arte": ["restos_fiesta", 90, 70],
                "texto": "La primera de todas, abajo del todo, dice: «Qué vista tan bonita, y yo sin nadie a quien decírselo». Lo demás le cayó encima.",
                "ojo": "La queja de abajo no era una queja. Suele pasar."},
            "decide": "da", "logro": "La montaña de quejas ya no amenaza a nadie.", "ia": "Sobre lo del cumpleaños. Fue un martes. Yo sí me acordé. No dije nada.",
            "fin": [
                {"digo": "La primera decía que la vista es bonita. Sube a verla.", "responde": "¿Bonita? Me quejo de que… de que… oye. Es verdad. ¡Es verdad! ¡Me quejo de no haber venido antes!",
                    "luego": "Subimos cada tarde. No decimos nada. Nos quejamos al bajar.", "razas": {"mohocrata": 4, "jubilado": 1}},
                {"digo": "He empujado un poco. Cae hacia los Jubilados.", "responde": "¡Alud de quejas! ¡Cuarenta años de golpe! ¡Y todas con acuse de recibo! Eres de los nuestros.",
                    "luego": "Los Jubilados están contestándolas una por una. Les hemos dado trabajo hasta enero.", "razas": {"mohocrata": 4, "jubilado": -4}, "pieza": True},
            ],
        },
    ],
    "cumbre": [
        {
            "id": "grulla", "nombre": "La grulla que no despega", "muro": "papel",
            "plano": """
     ####     
     #..#     
######..######
#............#
##..........##
 ##........## 
  #...N....#  
  ##......##  
   ##....##   
    #DDD#    G
      b       
 a            
""",
            "da": {"nombre": "Pestaña Ligera (Desplegadora)", "raza": "plegado",
                "hola": "Mire al cielo. ¿Ve algo? Exacto. Ahí tendría que estar.",
                "pregunta": "¿Qué tendría que estar ahí?",
                "cuenta": "Mi grulla. La plegué grande, para volar. Está lista desde hace un año y no despega. El hangar abre cuando sopla el viento, y el viento hay que pedirlo por escrito. Yo no pido cosas por escrito. Es una cuestión de principios. Pídalo usted.",
                "vale": "Si despega, agáchese."},
            "cosas": {
                "a": {"nombre": "Ventilador con ventanilla", "arte": ["generador", 56, 60], "hecho": "Rellenas «Solicitud de brisa». En «motivo» pones «una grulla». Aprobado con lágrimas."},
                "b": {"nombre": "Veleta del hangar", "arte": ["antena", 40, 70], "pide": ["a"], "pone": ["D"],
                    "falta": "Soplas. Con ganas. La veleta te mira con lástima.", "hecho": "La brisa solicitada llega puntual. La veleta gira y el hangar se despliega."},
            },
            "dentro": {"nombre": "La grulla", "raza": "maquina", "arte": ["papelera_que_te_devuelve_lo_que_tiras", 70, 74],
                "hola": "Cruje. Estira un ala. La vuelve a doblar por la misma línea.",
                "pregunta": "¿Te da miedo volar?", "cuenta": "Abre el pico. Dentro hay algo escrito a lápiz: «¿Y si al bajar ya no me sale la forma?».",
                "vale": "Es una buena pregunta."},
            "decide": "dentro", "logro": "La grulla ha tomado una decisión.", "ia": "Miedo a perder la forma. Tú la pierdes cada semana y te la pones de otro.",
            "fin": [
                {"digo": "Si pierdes la forma, serás otra cosa. Yo lo hago a diario.", "responde": "Te mira las piezas, una por una. Cruje. Corre. Y de pronto hay menos papel en el suelo.",
                    "luego": "Una pluma de papel. Lleva escrito: «Sigo siendo yo. Más o menos».", "otro": "¡Ha volado! Se ha desplegado allá arriba y era un mapa del cielo. Yo no le había puesto eso.",
                    "razas": {"plegado": 4}},
                {"digo": "Quédate. Serás la mejor grulla de tierra.", "responde": "Baja las alas. Asiente. Te regala una pieza que guardaba para el viaje.",
                    "luego": "Anda por el hangar con mucha dignidad. Ha pedido un sombrero.", "otro": "Grulla de tierra. Los Archivistas la han sellado. Está de moda y a mí me da rabia.",
                    "razas": {"plegado": 1}, "pieza": True},
            ],
        },
        {
            "id": "ventanilla", "nombre": "La ventanilla número cero", "muro": "archivador",
            "plano": """
##############
#............#
#............#
#..#########.#
#............#
#............#
########..#..#
#.........#..#
#....X....#..#
#.........#DD#
###########   
        G     
     a      b 
""",
            "da": {"nombre": "Aspirante Cartulina (Plegado)", "raza": "plegado",
                "hola": "Buenos días. Si viene por la ventanilla cero, soy el anterior a usted. Y el anterior a mí.",
                "pregunta": "¿Qué se pide en la ventanilla cero?",
                "cuenta": "Permiso para pedir permiso. Sin él, todo lo que he hecho en la vida es irregular: nací, incluso. La sala tiene un pasillo larguísimo y abre con el impreso cero, que solo se rellena sin rellenarlo.",
                "vale": "No le digo adiós. No tengo permiso."},
            "cosas": {
                "a": {"nombre": "Impreso cero", "arte": ["acta", 50, 56], "cuando": ["still"],
                    "falta": "Vas a escribir y el impreso se tacha solo. No hagas nada. Un rato. Delante de él.", "hecho": "No escribes nada, con muchísimo cuidado. El impreso queda perfecto."},
                "b": {"nombre": "Buzón de la sala", "arte": ["terminal", 48, 58], "pide": ["a"], "pone": ["D"],
                    "falta": "«Falta el impreso cero». Lo dice un sello. El sello también está sin sellar.", "hecho": "Entregas el impreso vacío. «Impecable», dice la puerta."},
            },
            "visto": {"nombre": "Ventanilla cero", "arte": ["panel", 64, 70],
                "texto": "No hay nadie. Solo un sello y un cartel: «Sírvase usted mismo. Siempre ha podido».",
                "ojo": "Toda la vida pidiendo permiso y era autoservicio."},
            "decide": "da", "logro": "La ventanilla cero ha atendido a alguien.", "ia": "«Siempre ha podido». Me ha dado un vuelco la placa base. No lo comentes.",
            "fin": [
                {"digo": "No hay nadie. El sello lo pones tú.", "responde": "¿Yo? ¿A mí mismo? …(Se sella la frente. Respira hondo.) Vaya. Pues no duele. Pues ya he nacido.",
                    "luego": "Hoy he cruzado una calle sin preguntar. He vuelto a cruzarla, por gusto.", "razas": {"plegado": 4}},
                {"digo": "Permiso concedido. Son quince tasas.", "responde": "¡Quince! ¡Qué trámite tan completo! Tenga, tenga. ¡Esto sí que es una administración!",
                    "luego": "He enmarcado el recibo. El permiso no lo encuentro, pero el recibo es precioso.", "razas": {"plegado": 3}, "pieza": True},
            ],
        },
    ],
    "camino": [
        {
            "id": "caries", "nombre": "La caries del camino", "muro": "diente",
            "plano": """
 #####  ##### 
##...####...##
#............#
#............#
#.....X......#
##..........##
 #..##..##..# 
 #.##....##.# 
 ###......### 
   ##DDD##    
  a    b    G 
""",
            "da": {"nombre": "Doctora Encía (Grux)", "raza": "grux",
                "hola": "Diga «ah». No, usted no. El suelo.",
                "pregunta": "¿Le pasa algo al suelo?",
                "cuenta": "Este camino es una mandíbula. Y ahí debajo hay una caries del tamaño de mi cuñado. La muela está sensible: solo se abre si la anestesias. Con frío. Hay un bidón de menta que quita el sentido.",
                "vale": "Y enjuáguese."},
            "cosas": {
                "a": {"nombre": "Bidón de menta", "arte": ["aceite", 50, 62], "hecho": "Te cargas un cubo de menta. No notas la lengua. Las IAs, tampoco. Qué paz."},
                "b": {"nombre": "Encía inflamada", "arte": ["grieta", 60, 38], "pide": ["a"], "pone": ["D"],
                    "falta": "La tocas y todo el camino dice «¡AY!». Se te cae un cartel encima.", "hecho": "Menta. El camino suspira y abre la boca. Un poco más. Ahí."},
            },
            "visto": {"nombre": "Fondo de la caries", "arte": ["restos_fiesta", 80, 56],
                "texto": "Un pueblecito diminuto. Con farolas. Las bacterias te saludan y sacan una pancarta: «NO AL EMPASTE».",
                "ojo": "Tienen alcalde. Y está sonriendo. No le devuelvas la sonrisa, que se muda."},
            "decide": "da", "logro": "La caries del camino está resuelta.", "ia": "Un pueblo entero viviendo de lo que se pudre. Me suena. Vivo en tu cabeza.",
            "fin": [
                {"digo": "Vive gente ahí. Póngale una corona y déjelos.", "responde": "¿Gente? ¿Pagan alquiler? …¡Una corona de oro con vistas! ¡Es usted un genio inmobiliario!",
                    "luego": "Están encantados. Tienen lista de espera y piscina. No pregunte de qué.", "razas": {"grux": 4}},
                {"digo": "Empaste. Rápido y sin mirar.", "responde": "¡A empastar! …¿Ha oído una vocecita? Yo tampoco. Tenga, lo que sobró del molde.",
                    "luego": "El camino mastica de maravilla. De noche se oye un himno muy bajito.", "razas": {"grux": 2, "plegado": 1}, "pieza": True},
            ],
        },
        {
            "id": "hada", "nombre": "El ratón que cobraba dientes", "muro": "ladrillo",
            "plano": """
   #######    
  ##.....##   
 ##.......##  
##....N....## 
#...........# 
#...........# 
###...##...## 
  #..#  #..#  
  #dd#  #DD#  
 a         b G
              
""",
            "da": {"nombre": "Barón Colmillete (Grux)", "raza": "grux",
                "hola": "¿Tú crees en el Ratón? Yo no. Pero me debe ochocientos.",
                "pregunta": "¿Qué ratón?",
                "cuenta": "El que cambia dientes por monedas. Lleva siglos sin pagar y tiene la mansión ahí: dos agujeros, uno para la gente y otro para él. La puerta de la gente pide un diente de leche. Yo no tengo: nací con todos.",
                "vale": "Si te paga, me avisas. Si no, también."},
            "cosas": {
                "b": {"nombre": "Almohada en la puerta", "arte": ["calcetines_que_se_emparejan_solos", 56, 40], "pone": ["D"], "cuando": ["spare"], "cobra": True,
                    "falta": "Hay que dejar algo del cuerpo debajo de la almohada. No llevas ninguna pieza de repuesto.", "hecho": "Dejas una pieza de repuesto bajo la almohada. No es un diente, pero la intención es de leche."},
                "a": {"nombre": "Ratonera", "arte": ["grieta", 46, 34], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "Es un agujero de ratón. De un ratón próspero, pero de ratón.", "hecho": "Cabes. No preguntas cómo. Huele a queso caro."},
            },
            "dentro": {"nombre": "El Ratón", "raza": "maquina", "arte": ["raton_de_ordenador_que_huye", 60, 50],
                "hola": "¡No tengo cambio! ¡No tengo cambio! …Ah. No eres Grux. Pasa. Limpia los pies.",
                "pregunta": "¿Para qué quieres tantos dientes?", "cuenta": "Para nada. Al principio era un detalle bonito con los niños. Luego vinieron los adultos con el recibo. Ahora hay un mercado, una lonja y un camino entero. Todo por un detalle.",
                "vale": "Qué responsabilidad."},
            "decide": "dentro", "logro": "El Ratón ha saldado su cuenta.", "ia": "Hizo algo bonito y le montaron una economía encima. Nunca hagas nada bonito.",
            "fin": [
                {"digo": "Jubílate. Que cada uno se quede sus dientes.", "responde": "¿Se puede? ¿Dejarlo así, sin más? …Coge lo que quieras. Yo me voy a un sitio con queso.",
                    "luego": "En la puerta hay una nota: «Cerrado por felicidad».", "otro": "¿Jubilado? ¡Con mis ochocientos! …¿Tú sabes si el queso cotiza?",
                    "razas": {"jubilado": 3, "grux": -3}, "pieza": True},
                {"digo": "Págale al Barón y seguid con el negocio.", "responde": "Ochocientos. Contados. Con lo que cuesta contar con estas manitas. Bueno: el espectáculo debe continuar.",
                    "luego": "¿Traes diente? ¿No? Pues circulando, que hay cola.", "otro": "¡Ochocientos! ¡Existe! ¡He llorado! Me he cobrado la lágrima.",
                    "razas": {"grux": 4}},
            ],
        },
    ],
    "valle": [
        {
            "id": "circulo", "nombre": "El círculo clandestino", "muro": "seto",
            "plano": """
    ######    
  ###....###  
 ##........## 
 #..........# 
##....N.....##
#............#
##..........##
 #..........# 
 ##........## 
  ###DDD####  
     K   b    
 G            
""",
            "da": {"nombre": "Inspectora Noventa (Plegado)", "raza": "plegado",
                "hola": "Perdone la molestia. ¿Ha visto usted alguna curva? No la describa, por favor.",
                "pregunta": "¿Curvas? ¿Aquí?",
                "cuenta": "Hay gente que se reúne ahí de noche a dibujar redondeles. Redondeles. El portero pregunta cuántas esquinas tiene usted. Yo no puedo contestar: tengo ciento doce y se me nota. La respuesta que quieren es «ninguna».",
                "vale": "No me lo cuente dibujando."},
            "portero": {"nombre": "Portero Sin Vértices", "raza": "plegado",
                "hola": "Shh. ¿Cuántas esquinas?",
                "clave": "Ninguna.", "responde": "Ninguna… (se le escapa una lágrima redonda). Pasa, hermano. Rodando, si puedes.",
                "abierto": "Rueda tranquilo.", "abre": "D"},
            "cosas": {
                "b": {"nombre": "Seto recién podado", "arte": ["grieta", 52, 36], "pone": ["D"], "ruido": 1000,
                    "hecho": "Entras por el seto. Dejas un agujero con tu forma, llena de esquinas. Qué falta de tacto."},
            },
            "dentro": {"nombre": "Compás Prohibido", "raza": "plegado",
                "hola": "¡Escondedlo! …Ah, eres tú. Mira. Lo hemos hecho entre todos. No empieza en ninguna parte.",
                "pregunta": "¿Por qué lo hacéis a escondidas?", "cuenta": "Porque una esquina se puede archivar. Un círculo, no: ¿dónde lo doblas? Mi padre murió sin ver uno. Le enseñé una moneda y me dijo «no digas tonterías, hijo».",
                "vale": "Es muy redondo."},
            "decide": "dentro", "logro": "El círculo ha dejado de ser un secreto.", "ia": "Una secta que dibuja redondeles. Lo más sano que he visto en este valle.",
            "fin": [
                {"digo": "Enseñádselo a la Inspectora. Creo que le gustará.", "responde": "¿A ella? Tiene ciento doce esquinas. …Bueno. Empezaremos por un óvalo.",
                    "luego": "Vino. Lo miró una hora. Preguntó si se podía tocar.", "otro": "He visto uno. No tiene fin. Lo he recorrido con el dedo y sigo. Sigo. Disculpe que no le mire: sigo.",
                    "razas": {"plegado": 4}},
                {"digo": "Me callo si me dais algo.", "responde": "Un chantaje. Qué cosa tan retorcida. Casi una curva. Toma.",
                    "luego": "Hemos cambiado la contraseña. Tú tranquilo: no te la diré.", "otro": "¿Nada? ¿Ni una curvita? Qué alivio. Y qué pena. Y qué alivio.",
                    "razas": {"plegado": -2, "grux": 2}, "pieza": True},
            ],
        },
        {
            "id": "publico", "nombre": "El público que se quedó", "muro": "telon",
            "plano": """
################
#..............#
#..##......##..#
##..##.N..##..##
 ##..........## 
  ##........##  
   ##......##   
    ##....##    
     #DDD##     
       b     G  
  a             
""",
            "da": {"nombre": "Taquillera Butacón (Grux)", "raza": "grux",
                "hola": "La función acabó en primavera. El público, no.",
                "pregunta": "¿No se van?",
                "cuenta": "No se van. Dicen que falta el final. Y ocupan ochenta butacas que podría cobrar otra vez. El teatro solo se abre tras el tercer aviso, y el timbre de avisos está suelto por ahí. Dale tres veces. Con intención.",
                "vale": "Son dos dientes. Es broma. ¿O no?"},
            "cosas": {
                "a": {"nombre": "Timbre de avisos", "arte": ["contestador", 50, 48], "ruido": 700, "hecho": "Riiing. Riiing. Riiing. Se te arregla la postura sola."},
                "b": {"nombre": "Cordón de terciopelo", "arte": ["panel", 50, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "«Aún no han dado el tercer aviso», dice un cartel con pajarita.", "hecho": "Tercer aviso dado. El cordón se descuelga como si lo hubiera ensayado."},
            },
            "dentro": {"nombre": "Espectador de la fila 1", "raza": "eco",
                "hola": "…silencio. Va a empezar. O a acabar. Bar.",
                "pregunta": "¿Qué estáis esperando?", "cuenta": "…esperando. Al final el protagonista tenía que decir una frase, y se fue la luz. Ya no volvió. Llevamos meses pensando cuál era. Era.",
                "vale": "(Te vas de puntillas.)"},
            "decide": "dentro", "logro": "La función ha terminado.", "ia": "Ochenta personas pendientes de lo que digas. Y no has dicho una burrada. Raro.",
            "fin": [
                {"digo": "Subir al escenario: «Y entonces se fueron todos a cenar».", "responde": "…a cenar. A CENAR. ¡Claro! ¡Era eso! ¡Bravo! ¡Avo!",
                    "luego": "…qué final. Me ha dado hambre. Ambre.", "otro": "¡Se han ido! ¡Ochenta butacas calentitas! ¡Las cobro como «usadas por famosos»!",
                    "razas": {"eco": 4, "grux": 2}},
                {"digo": "Subir al escenario: «Continuará».", "responde": "…¿continuará? ¡CONTINUARÁ! ¡Que nadie se mueva! ¡Eva!",
                    "luego": "…calla. Seguro que ya sigue. Igue.", "otro": "¿Continuará? ¡Eso es otra entrada! ¡Cada día! ¡Eres un artista y un delincuente! Toma tu comisión.",
                    "razas": {"grux": 4, "eco": -1}, "pieza": True},
            ],
        },
    ],
    "canon": [
        {
            "id": "ultima_palabra", "nombre": "La discusión sin dueño", "muro": "roca",
            "plano": """
   #####  ####  
 ###...####..## 
##............##
#......##......#
#......##......#
#....X.........#
##............##
 ##...........# 
  ###DDD####### 
G    b          
         a      
""",
            "da": {"nombre": "Réplica Mayor (Eco)", "raza": "eco",
                "hola": "…pues tú más. Perdona. No era contigo. Igo.",
                "pregunta": "¿Con quién discutes?",
                "cuenta": "…discutes. Con la cueva. Alguien gritó «¡y tú más!» hace treinta años y sigue rebotando. No me deja dormir. Para entrar hay que tener la última palabra, y la cueva siempre la tiene. A no ser que le des la razón. Ón.",
                "vale": "Y tú más. Perdón. Ón."},
            "cosas": {
                "a": {"nombre": "Libro de disculpas", "arte": ["acta", 50, 54], "hecho": "Capítulo uno: «Tienes razón». Capítulo dos: «No, en serio». Lo memorizas con esfuerzo."},
                "b": {"nombre": "Boca de la cueva", "arte": ["grieta", 60, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "«¡Déjame pasar!» «¡Y TÚ MÁS!» No sabes contestar a eso. Nadie sabe.", "hecho": "«Tienes razón», dices. La cueva se queda sin nada que decir. Y sin puerta."},
            },
            "visto": {"nombre": "El grito", "arte": ["altavoz_que_solo_reproduce_silencio", 56, 56],
                "texto": "«¡Y tú más!», y detrás, mucho más bajito, algo que nadie había oído desde fuera: «…pero no te vayas».",
                "ojo": "Treinta años gritando la parte equivocada. Muy de la familia."},
            "decide": "da", "logro": "La discusión del cañón ha terminado.", "ia": "«Pero no te vayas». …No, nada. Se me ha pegado del eco.",
            "fin": [
                {"digo": "El grito acaba en «…pero no te vayas».", "responde": "…no te vayas. No te vayas. …Era mi voz. Era mi hermana la que se iba. Iba.",
                    "luego": "…le he escrito. Ha contestado «y tú más». Con un dibujito. Ito.", "razas": {"eco": 4}},
                {"digo": "He ganado yo. Le he gritado más fuerte.", "responde": "…¿más fuerte? …No se oye nada. Qué bien. Qué raro. Aro.",
                    "luego": "…duermo de maravilla. Sueño que me gritan. Itan.", "razas": {"eco": 1, "grux": 2}, "pieza": True},
            ],
        },
        {
            "id": "puente", "nombre": "El peaje del puente que no hay", "muro": "hueso",
            "plano": """
##############  
#............###
#..............#
##....N........#
 ###........####
   ##......##   
    #......#    
   ##......##   
   #........#   
   ###DD#####   
      b     G   
  a             
""",
            "da": {"nombre": "Grumete Molar (Grux)", "raza": "grux",
                "hola": "¡Alto! Peaje del puente. ¿Qué puente? Ese. ¿No lo ves? Más caro entonces.",
                "pregunta": "Ahí no hay ningún puente.",
                "cuenta": "Lo sé yo y lo sabes tú, pero mi jefe no. Lleva un año sentado ahí dentro, «en la mitad del puente», y no se mueve por si se cae. La puerta pide el pie firme: hay que llegar con las botas de obra. O con vértigo.",
                "vale": "Cuidado con el hueco. Es de los caros."},
            "cosas": {
                "a": {"nombre": "Botas de obra", "arte": ["zapatilla_gps", 54, 40], "hecho": "Pesan una barbaridad. Ahora andas como quien ha construido algo."},
                "b": {"nombre": "Tabla del principio", "arte": ["placa", 60, 40], "pide": ["a"], "pone": ["D"],
                    "falta": "Pisas flojo. «Este no ha visto un puente en su vida», dice una voz.", "hecho": "¡PUM, PUM! «Eso es un pie firme», dice la voz. Se abre el puente. O sea, la puerta."},
            },
            "dentro": {"nombre": "Capataz Vigueta (Grux)", "raza": "grux",
                "hola": "¡No corras! ¡Que se mueve! ¿Lo notas? Es una obra magnífica.",
                "pregunta": "¿Seguro que esto es un puente?", "cuenta": "…(muy bajito) No. Vendí las vigas el primer día. Las vendí muy bien. Luego vinieron con flores y una banda de música, y ya no supe por dónde bajarme.",
                "vale": "Muy… estable."},
            "decide": "dentro", "logro": "El puente que no hay ya tiene solución.", "ia": "Un año sentado en una mentira por no bajarse. Y mira que está a ras de suelo.",
            "fin": [
                {"digo": "Dame la mano. Bajamos juntos y no digo nada.", "responde": "Despacio. Ya. ¿Ya? …Estaba a ras de suelo. Todo el año. Qué buen puente hubiera sido.",
                    "luego": "Voy a construir uno. Pequeñito. De verdad. Me da más miedo que el otro.", "otro": "¡Ha bajado! Dice que el puente «ya ha cumplido». Yo sigo cobrando. A menos.",
                    "razas": {"grux": 3, "eco": 2}},
                {"digo": "Vende los dos extremos por separado.", "responde": "¡Los dos extremos! ¡Y el medio en alquiler! ¿Quieres ser socio? Toma, a cuenta.",
                    "luego": "Extremo norte, vendido. El sur se resiste: pregunta dónde está.", "otro": "Ahora tengo que cobrar en dos puentes. Los dos preciosos. Los dos, nada.",
                    "razas": {"grux": 4, "eco": -2}, "pieza": True},
            ],
        },
    ],
}
