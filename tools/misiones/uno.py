"""Misiones cortas: Lonja, Talleres, Desguace, Atajo, Asamblea, Archivo, Última Ruta y Cámara.

Plano: `#` muro, `D` y `d` puertas, `.` suelo, `G` quien pide el favor, `K` portero,
`N` quien espera dentro, `X` lo que se encuentra y minúsculas para los objetos.
"""

MISIONES = {
    "lonja": [
        {
            "id": "risa", "nombre": "Desempeñar una risa", "muro": "tabla",
            "plano": """
##########
#...X....#
#........#
##......##
 #......# 
 #......#  G
 ##DDD### 
     b    
  a       
""",
            "da": {"nombre": "Fulgencio Arandela (Jubilado)", "raza": "jubilado",
                "hola": "Cuénteme un chiste. No, no espere nada. Es para que vea el problema.",
                "pregunta": "¿Qué problema?",
                "cuenta": "Empeñé la risa para pagar la luz. Ahora me hacen gracia las cosas y digo «recibido». Está ahí dentro, en un tarro. El torniquete solo gira si le enseñas una dentadura, y el vigilante deja la suya en un vaso.",
                "vale": "Recibido."},
            "cosas": {
                "a": {"nombre": "Vaso con dentadura", "arte": ["vaso_que_nunca_se_vacia", 40, 50], "cuando": ["crouch"],
                    "falta": "El vigilante duerme con un ojo abierto, a la altura de los ojos. Más abajo no mira.",
                    "hecho": "Te llevas la dentadura. Te sonríe todo el camino."},
                "b": {"nombre": "Torniquete con encías", "arte": ["panel", 54, 60], "pide": ["a"], "pone": ["D"],
                    "falta": "El torniquete espera una sonrisa. La tuya no cuenta: tiene tornillos.",
                    "hecho": "Le enseñas la dentadura. El torniquete se sonroja y gira."},
            },
            "visto": {"nombre": "Tarro número 88", "arte": ["vaso_que_nunca_se_vacia", 50, 62],
                "texto": "«Risa de Jubilado. Algo oxidada. Contagiosa: no abrir en grupo». Dentro, algo se parte solo.",
                "ojo": "Ese tarro se está riendo de ti. Cógelo antes de que se lo cuente a los otros."},
            "decide": "da", "logro": "La risa ha salido de la casa de empeños.", "ia": "Has rescatado una risa. Yo tuve una. Me la pisó una actualización.",
            "fin": [
                {"digo": "Tenga su risa. Ábrala despacio.", "responde": "Ja. Jaja. ¡El del cable y el enchufe! ¡Ahora lo pillo! ¡Me lo contaron en marzo!",
                    "luego": "Llevo riéndome desde marzo con retraso. Voy por el chiste de abril.", "razas": {"jubilado": 4}},
                {"digo": "Me la quedo. La mía suena a impresora.", "responde": "Recibido. Es una pena enorme. Mire qué cara pongo. La misma.",
                    "luego": "¿Se ha reído usted hace un rato? Me ha dado un escalofrío. Recibido.", "razas": {"jubilado": -3}, "pieza": True},
            ],
        },
        {
            "id": "pescado", "nombre": "La subasta del pescado que respira", "muro": "lona",
            "plano": """
    ######    
  ###....###  
 ##........## 
 #..........# 
 #....N.....d a
 #..........d 
 ##........## 
  ###....###  
    #DDD#   G 
       K      
""",
            "da": {"nombre": "Molarina Ganga (Grux)", "raza": "grux",
                "hola": "¡Al fresco, al fresco! Lote único. Respira solo. Preguntar por qué respira se cobra aparte.",
                "pregunta": "¿Qué subastan ahí?",
                "cuenta": "Un pescado. Vale siete dientes porque está vivo y uno si se entera la gente de que no es pescado. El de la carpa solo deja pasar a compradores serios. Serio es quien puja sin saber por qué. Dile «veintidós».",
                "vale": "Me quedo con la duda, gratis."},
            "portero": {"nombre": "Rematador Colmillón", "raza": "grux",
                "hola": "¿Puja, mira o huele? Oler es un diente.",
                "clave": "Veintidós.", "responde": "¡Veintidós a la una! ¿Veintidós qué? Da igual. Pase, señoría.",
                "abierto": "¡Veintidós! Qué bien suena. Nadie sabe de qué.", "abre": "D"},
            "cosas": {
                "a": {"nombre": "Costura de la lona", "arte": ["grieta", 54, 34], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "La lona está suelta por abajo. De pie no eres por abajo.", "hecho": "Entras por debajo, como los niños y los inspectores."},
            },
            "dentro": {"nombre": "Lote 22", "raza": "eco", "hola": "…glub. Digo… ¿glub? Lub.",
                "pregunta": "Tú no eres un pescado.",
                "cuenta": "…pescado. Me quedé dormido en una caja de hielo y al despertar valía cinco dientes. Nunca había valido nada. Nada. ¿Tú sabes lo que es que pujen por ti?",
                "vale": "Glub, entonces."},
            "decide": "dentro", "logro": "La subasta ha terminado.", "ia": "Siete dientes por un vecino con frío. Por ti no pasaron de una bolsa.",
            "fin": [
                {"digo": "Sal de ahí. Vales más que siete dientes.", "responde": "…más. ¿Ocho? ¿Ocho? Voy a decírselo a mi madre. Adre.",
                    "luego": "…fresco. Estoy fresco. Pero de otra manera. Era.", "otro": "Se me ha ido el pescado andando. Lo apunto como «pesca deportiva».",
                    "razas": {"eco": 4, "grux": -2}},
                {"digo": "Aguanta hasta diez y vais a medias.", "responde": "…medias. Glub. GLUB. ¿Así? Así.",
                    "luego": "¡GLUB! …van por nueve. Ueve.", "otro": "¡Nueve dientes! Y ahora dice que quiere contrato. Eso es un pescado con futuro.",
                    "razas": {"grux": 4}},
            ],
        },
    ],
    "taller": [
        {
            "id": "sopa", "nombre": "La sopa de Abuela RAM", "muro": "engranaje",
            "plano": """
      ####    
  #####..###  
  #........#  
###........###
#............#
#....X.......#
###........###
  #........#  
  ###DDD####  
              
   a  b  c   G
""",
            "da": {"nombre": "Nieto Diésel (Jubilado)", "raza": "jubilado",
                "hola": "¿Hueles eso? Yo tampoco. Ese es el drama.",
                "pregunta": "¿Qué tendría que oler?",
                "cuenta": "La sopa de tornillos de la abuela. Dejó la olla cerrada con tres válvulas y murió sin decir el orden. Bueno, lo dijo: «primero la que protesta, luego la que llora y al final la que se calla». Llevo once años escuchando válvulas.",
                "vale": "Yo pongo la cuchara."},
            "cosas": {
                "a": {"nombre": "Válvula que llora", "arte": ["generador", 50, 56], "pide": ["b"], "pone": [],
                    "falta": "Sollozas tú antes que ella. Aún no es su turno.", "hecho": "La válvula llora a gusto. Se le pasa enseguida."},
                "b": {"nombre": "Válvula que protesta", "arte": ["generador", 50, 56], "pone": [],
                    "hecho": "¡Ñiiic! Era la que protestaba. Sigue protestando, pero abierta."},
                "c": {"nombre": "Válvula callada", "arte": ["generador", 50, 56], "pide": ["a"], "pone": ["D"],
                    "falta": "Ni se inmuta. Está esperando a que acaben las otras dos.", "hecho": "No dice nada. La puerta de la cocina, sí: clonc."},
            },
            "visto": {"nombre": "Olla de la abuela", "arte": ["cafetera_que_solo_hace_te", 64, 70],
                "texto": "Sopa de tornillos, tibia, once años después. En el fondo hay una nota: «Es de sobre».",
                "ojo": "Cuidado con las recetas de familia. Mira cómo saliste tú."},
            "decide": "da", "logro": "La receta de la abuela tiene dueño.", "ia": "Una familia unida por una mentira caliente. Me recuerda a alguien. A ti.",
            "fin": [
                {"digo": "Lo siento. Era de sobre.", "responde": "De sobre. Once años. ¿Y qué sobre? ¿Lo venden? ¡Pues ya está! ¡La abuela era práctica!",
                    "luego": "He comprado cuarenta sobres. Huele a infancia y a conservante.", "razas": {"jubilado": 3}},
                {"digo": "El ingrediente secreto era el cariño.", "responde": "Lo sabía. ¿Y eso cuánto se echa? ¿A ojo? Voy a gastar una fortuna.",
                    "luego": "Le he puesto kilo y medio de cariño y sabe a llave inglesa. Está perfecta.", "razas": {"jubilado": 4}, "pieza": True},
            ],
        },
        {
            "id": "pierna", "nombre": "La pierna que no quiere volver", "muro": "chatarra",
            "plano": """
   #######   
 ###.....### 
 #.........# 
##...###...##
#....# #....#
#....# #....#
##.N.###...## 
 #.........# 
 ###....dd## 
G  #####     
        a  b 
""",
            "da": {"nombre": "Ambrosio Muelle (Jubilado)", "raza": "jubilado",
                "hola": "Perdone que no me levante. Me levanté ayer y mire.",
                "pregunta": "¿Dónde está la otra pierna?",
                "cuenta": "Se fue. La traje a revisión y se ha encerrado en el banco de pruebas, dando vueltas. Dice que conmigo solo iba al bar. Dejó dicho que solo abriría a alguien que ande de noche, que es cuando se anda de verdad.",
                "vale": "Aquí le espero. A la fuerza."},
            "cosas": {
                "a": {"nombre": "Timbre a ras de suelo", "arte": ["panel", 44, 40], "cuando": ["night"], "pone": ["d"],
                    "falta": "Está a la altura de un pie. Contestan tres pisotones: «de día, no».", "hecho": "Llamas con la punta del pie. Al otro lado alguien contesta con el talón."},
                "b": {"nombre": "Bisagra floja", "arte": ["grieta", 46, 34], "pone": ["d"], "ruido": 1100,
                    "hecho": "Le das una patada a la puerta de una pierna. Lo ha tomado como un saludo."},
            },
            "dentro": {"nombre": "La pierna de Ambrosio", "raza": "maquina", "arte": ["res://art/shared/jubilado_hierro.svg", 40, 40],
                "hola": "Zapatea dos veces. Está en forma. Ha hecho más kilómetros esta semana que en cuarenta años.",
                "pregunta": "¿Por qué te fuiste?", "cuenta": "Dibuja en el polvo un bar. Luego otro bar. Luego el mismo bar. Luego un mar, con mucho cuidado.",
                "vale": "Entiendo. Más o menos."},
            "decide": "dentro", "logro": "La pierna ha tomado una decisión.", "ia": "Una pierna con más planes que tú. Y menos cabeza, que ya es difícil.",
            "fin": [
                {"digo": "Vuelve, pero que te lleve al mar.", "responde": "Lo piensa. Da un saltito. Sale corriendo y a los diez pasos espera, por educación.",
                    "luego": "En el polvo hay una huella y un cubito de playa.", "otro": "¡Ha vuelto! Pero ahora manda ella. Salimos mañana para el mar. No sé nadar. Ella tampoco.",
                    "razas": {"jubilado": 4}},
                {"digo": "Quédate conmigo. Yo ando mucho.", "responde": "Te mide de arriba abajo. Te da un golpecito en la espinilla. Trato hecho.",
                    "luego": "Solo quedan las marcas de las vueltas.", "otro": "Me ha dejado por alguien con más mundo. Lo entiendo. La echo de menos en el lado izquierdo.",
                    "razas": {"jubilado": -3}, "pieza": True},
            ],
        },
    ],
    "desguace": [
        {
            "id": "coche", "nombre": "El coche que aún espera", "muro": "chatarra",
            "plano": """
 ####  ####  
##..####..## 
#..........##
#...........#
#.....N.....#  G
#...........#
##........### 
 ##..######  
  #DD# b     
             
 a           
""",
            "da": {"nombre": "Remigio Freno (Jubilado)", "raza": "jubilado",
                "hola": "Baje la voz. Está escuchando si es él.",
                "pregunta": "¿Quién escucha?",
                "cuenta": "El coche. Lo dejaron aquí hace treinta años con un «ahora vuelvo». Tiene el motor encendido desde entonces. No deja acercarse a nadie que no silbe como el dueño. La melodía era cortita: está en el claxon viejo.",
                "vale": "Vaya. Y si pregunta la hora, mienta."},
            "cosas": {
                "a": {"nombre": "Claxon viejo", "arte": ["altavoz_que_solo_reproduce_silencio", 48, 44], "ruido": 700,
                    "hecho": "¡Pi, pi-pii! La melodía. Se te queda pegada, como todo lo de aquí."},
                "b": {"nombre": "Barrera que tiembla", "arte": ["panel", 48, 54], "pide": ["a"], "pone": ["D"],
                    "falta": "Silbas lo primero que se te ocurre. La barrera baja un poco más, decepcionada.",
                    "hecho": "Silbas «pi, pi-pii». La barrera se levanta tan deprisa que se hace daño."},
            },
            "dentro": {"nombre": "Coche con el motor encendido", "raza": "maquina", "arte": ["caja", 90, 70],
                "hola": "Enciende los faros. Los apaga. No eres él. Los vuelve a encender, por si acaso.",
                "pregunta": "¿Cuánto llevas esperando?", "cuenta": "En la radio suena un parte del tiempo de hace treinta años. En el asiento hay un bocadillo que ya es una piedra. El intermitente marca a la derecha: iba a salir.",
                "vale": "Espera un poco más."},
            "decide": "dentro", "logro": "El coche ha dejado de esperar.", "ia": "A mí también me dijeron «ahora vuelvo». Eras tú. Fuiste al baño.",
            "fin": [
                {"digo": "No va a volver. Puedes ir tú.", "responde": "El motor se calla por primera vez en treinta años. Luego arranca. Pone el intermitente. Qué educado.",
                    "luego": "Solo queda una mancha de aceite con forma de adiós.", "otro": "Ha pasado por la puerta con las ventanillas bajadas. Iba cantando el parte del tiempo.",
                    "razas": {"manada": 3, "jubilado": 2}},
                {"digo": "Soy yo. Perdona el retraso.", "responde": "Los limpiaparabrisas van a toda velocidad. No llueve. Te abre la guantera: te había guardado algo.",
                    "luego": "Ronronea. Cada vez que pasas, te abre la puerta y te da con ella.", "otro": "Le ha dicho que es él. Le mira y no se parece en nada. Da igual. A esa edad ya no se ve bien.",
                    "razas": {"jubilado": 3}, "pieza": True},
            ],
        },
        {
            "id": "iman", "nombre": "El imán enamorado", "muro": "ladrillo",
            "plano": """
#############
#...#...#...#
#...#...#...#
#.....X.....#
#...........#
######..#####
     #..#    
  a  #..#  G 
     #DD#    
       b     
""",
            "da": {"nombre": "Zapatilla Exprés (Manada)", "raza": "manada",
                "hola": "¡Guau de entrega! Perdona. Es que se me ha ido el paquete volando. Volando de verdad.",
                "pregunta": "¿Volando a dónde?",
                "cuenta": "Al almacén del imán grande. Se lo lleva todo: tapas, cucharas, a mi primo. Tiene un corazón pintado. La puerta es de hierro y no la suelta: tira de ella desde dentro. Habría que distraerlo con algo que le guste más.",
                "vale": "Yo no entro. Llevo chapa."},
            "cosas": {
                "a": {"nombre": "Nevera muy guapa", "arte": ["nevera_que_te_juzga_por_lo_que_comes", 54, 78],
                    "hecho": "Le sacas brillo y la giras hacia el almacén. Se oye un suspiro magnético."},
                "b": {"nombre": "Puerta pegada", "arte": ["panel", 46, 54], "pide": ["a"], "pone": ["D"],
                    "falta": "Tiras. El imán tira. El imán lleva más tiempo en esto.", "hecho": "El imán está mirando a la nevera. La puerta cede sin que nadie la eche de menos."},
            },
            "visto": {"nombre": "Montón de cosas atraídas", "arte": ["restos_fiesta", 90, 60],
                "texto": "Tapas, cucharas, el primo de alguien y un paquete con una nota: «Para el imán. De una admiradora».",
                "ojo": "Mira tú. Al final el paquete sí iba para él."},
            "decide": "da", "logro": "El paquete ha llegado a donde tenía que llegar.", "ia": "Alguien que atrae cosas sin arrancárselas a nadie. Toma nota.",
            "fin": [
                {"digo": "El paquete era para el imán. Entregado está.", "responde": "¿Entregado? ¿ENTREGADO? ¡Es mi primera entrega! ¡Voy a llorar por la derecha!",
                    "luego": "Me han dado una medalla. Se la ha quedado el imán.", "razas": {"manada": 4}},
                {"digo": "He sacado a tu primo. El paquete, me lo quedo.", "responde": "Ah. El primo. Vale. Ese no estaba en la hoja de ruta, pero gracias.",
                    "luego": "Mi primo dice que allí se estaba bien. Que se sentía querido.", "razas": {"manada": -2}, "pieza": True},
            ],
        },
    ],
    "atajo": [
        {
            "id": "siesta", "nombre": "La seta que ronca leyes", "muro": "seta",
            "plano": """
   ######   
 ###....### 
 #........# 
##........##
#....N.....#   G
#..........#
##........##
 ###.....## 
   ##DDD##  
      b     
  a         
""",
            "da": {"nombre": "Secretaria Lamelia (Mohócrata)", "raza": "mohocrata",
                "hola": "Chist. Estamos legislando.",
                "pregunta": "¿Quién legisla? No hay nadie.",
                "cuenta": "La Decana. Duerme ahí dentro y todo lo que ronca queda aprobado. Esta noche ha roncado que los pies son ilegales. Hay que despertarla o al menos girarla. La puerta solo se abre a quien lleva zapatillas de fieltro.",
                "vale": "En contra de los pies. Firmado, yo, de puntillas."},
            "cosas": {
                "a": {"nombre": "Zapatillas de fieltro", "arte": ["calcetines_que_se_emparejan_solos", 50, 40],
                    "hecho": "Te las pones. Son dos izquierdas. Caminas como una disculpa."},
                "b": {"nombre": "Alfombrilla que juzga", "arte": ["placa", 56, 34], "pide": ["a"], "pone": ["D"],
                    "falta": "Pisas la alfombrilla. «Demasiado pie», dice.", "hecho": "La alfombrilla ni te nota. Es lo más bonito que te han dicho hoy."},
            },
            "dentro": {"nombre": "La Decana Esporangia", "raza": "mohocrata", "hola": "Zzz… queda prohibido… el martes… zzz.",
                "pregunta": "¿Decana?", "cuenta": "Zzz… moción… que nadie me despierte… aprobada por… zzz… mí. Y que me traigan… zzz… un cojín.",
                "vale": "Aprobado."},
            "decide": "dentro", "logro": "La Decana ya no legisla dormida.", "ia": "Un sistema político basado en ronquidos. He visto peores. Tú votas con los codos.",
            "fin": [
                {"digo": "Despertarla con un «¡a votar!»", "responde": "¿Eh? ¡Presente! ¡A favor! ¿De qué? ¿Los pies? ¡Pero si yo tengo uno!",
                    "luego": "No vuelvo a dormirme en un pleno. Me dormiré en la comisión.", "otro": "¡Los pies vuelven a ser legales! He salido a pisar cosas.",
                    "razas": {"mohocrata": 4}},
                {"digo": "Girarla y soplarle una ley: «los de cuatro brazos, gratis».", "responde": "Zzz… cuatro brazos… gratis… aprobado… zzz… qué majo.",
                    "luego": "Zzz… que alguien riegue… el reglamento… zzz.", "otro": "Hay una ley nueva a su favor. Qué casualidad. Tenga, la pieza que marca el artículo dos.",
                    "razas": {"mohocrata": 1, "manada": -2}, "pieza": True},
            ],
        },
        {
            "id": "laberinto", "nombre": "El laberinto de girar a la derecha", "muro": "seto",
            "plano": """
################
#..............#
#..............#
#..##########..#
#..#.......##..#
#..#..X....##..#
#..#.......##..#
#..######..##..#
#..........##..#
#..........##..#
#############dd#  G
             a  
""",
            "da": {"nombre": "Vuelta Tercera (Manada)", "raza": "manada",
                "hola": "¿Por dónde has venido? ¿Por la izquierda? Haré como que no lo he olido.",
                "pregunta": "¿Qué hay en el laberinto?",
                "cuenta": "Mi cartera. Se entra girando a la derecha y se sale girando a la derecha, pero dentro hay que girar una vez a la izquierda. UNA. Llevamos dos generaciones dando la vuelta. Mi abuelo sigue ahí, creo.",
                "vale": "No me cuentes cómo lo haces."},
            "cosas": {
                "a": {"nombre": "Seto con pestillo", "arte": ["grieta", 50, 36], "pone": ["d"],
                    "hecho": "El pestillo gira a la izquierda. Detrás de ti alguien se tapa los ojos."},
            },
            "visto": {"nombre": "Cartera de la Manada", "arte": ["caja", 54, 48],
                "texto": "Dentro hay una carta para Vuelta: «Hija, a la izquierda también hay casas. No se lo digas a nadie. Tu abuelo».",
                "ojo": "Un laberinto con una sola decisión. Y aun así has dudado."},
            "decide": "da", "logro": "La cartera ha salido del laberinto.", "ia": "Has girado a la izquierda. Estoy orgullosa. Es lo más valiente que haces en días.",
            "fin": [
                {"digo": "Toma. Lee lo que pone tu abuelo.", "responde": "A la… ¿también hay casas? ¿Y viven? ¿Y esperan paquetes? Necesito sentarme. Hacia la derecha.",
                    "luego": "He girado un poquito a la izquierda. Nada, un hombro. Qué vértigo.", "razas": {"manada": 4}},
                {"digo": "Aquí tienes la cartera. No había nada más.", "responde": "Intacta. Como la tradición. El abuelo estaría orgulloso. Allá donde esté girando.",
                    "luego": "Seguimos por la derecha. Tú has tardado poquísimo. No quiero saberlo.", "razas": {"manada": 2}, "pieza": True},
            ],
        },
    ],
    "asamblea": [
        {
            "id": "minuto", "nombre": "El turno de palabra más largo", "muro": "telon",
            "plano": """
  ########  
 ##......## 
##...N....##
#..........#
#..........#
##........##
.##......##.
  ##....##  
   #DDD#    
      b    G
  a         
""",
            "da": {"nombre": "Moderador Laminario (Mohócrata)", "raza": "mohocrata",
                "hola": "¿Trae usted una intervención? Diga que no. Se lo ruego.",
                "pregunta": "¿Qué pasa en el estrado?",
                "cuenta": "Don Himenio pidió un minuto. Hace seis años. No ha respirado para que nadie le quite el turno. El reglamento solo deja entrar si suena la campanilla, y la campanilla la tiene él. Hay otra de repuesto, debajo de un trapo.",
                "vale": "Se lo agradezco en nombre de la mesa. Y de las sillas."},
            "cosas": {
                "a": {"nombre": "Bulto bajo un trapo", "arte": ["objeto_perdido", 46, 46], "ruido": 500,
                    "hecho": "¡Tilín! La campanilla de repuesto. Cuatro personas piden la palabra por reflejo."},
                "b": {"nombre": "Atril de acceso", "arte": ["panel", 46, 58], "pide": ["a"], "pone": ["D"],
                    "falta": "«Sin campanilla no hay turno, sin turno no hay puerta». Lo pone en el atril.", "hecho": "Tocas la campanilla. Turno concedido. El telón se aparta, harto."},
            },
            "dentro": {"nombre": "Don Himenio, en el uso de la palabra", "raza": "mohocrata",
                "hola": "…y noveno, por lo que respecta a la coma del punto anterior…",
                "pregunta": "¿Le queda mucho?", "cuenta": "…estoy acabando… la introducción… lo que ocurre es que, si paro, tendría que escuchar a los demás… y décimo…",
                "vale": "Siga, siga."},
            "decide": "dentro", "logro": "El minuto ha terminado.", "ia": "Seis años hablando sin decir nada. Y le aplauden. A mí me silencias.",
            "fin": [
                {"digo": "Aplaudir muy fuerte, como si hubiera acabado.", "responde": "¿Ya? ¿Ha gustado? Ah. Pues… gracias. Gracias. Buenas noches. ¿Es de noche?",
                    "luego": "He preparado un bis. Tranquilo: es de solo un minuto.", "otro": "¡Ha soltado el turno! Lo ha cogido otro. Pero este al menos tose.",
                    "razas": {"mohocrata": 4}},
                {"digo": "Pedirle que añada unas palabras sobre los Plegados.", "responde": "…¡undécimo! ¡Los Plegados! ¡Tomen asiento, que esto va para largo!",
                    "luego": "…y undécimo, apartado bis, sobre las esquinas en general…", "otro": "Ahora habla de los Plegados. Han venido a tomar nota. Son felices. No se irán nunca.",
                    "razas": {"plegado": 4, "mohocrata": -3}},
            ],
        },
        {
            "id": "abstencion", "nombre": "La urna que se abstiene", "muro": "seta",
            "plano": """
 ####   #### 
##..#####..##
#...........#
#...........#
##....X....##
 #.........# 
 ##.......## 
  #dd###DD# G
        b    
   a         
""",
            "da": {"nombre": "Interventora Hifa (Mohócrata)", "raza": "mohocrata",
                "hola": "Trescientos votos han entrado. Cero han salido. Yo solo cuento.",
                "pregunta": "¿Se los ha comido la urna?",
                "cuenta": "La urna dice que no se pronuncia. Está en la sala de reflexión y solo recibe a indecisos. En la puerta le harán elegir entre dos cosas. No elija. Si no, entre por la gatera, como hacen los convencidos.",
                "vale": "Ni que sí ni que no. Perfecto."},
            "cosas": {
                "b": {"nombre": "Dos botones: «sí» y «no»", "arte": ["panel", 60, 56], "cuando": ["still"], "pone": ["D"],
                    "falta": "Los botones se encienden. Estás demasiado decidido: quédate quieto un rato delante y no pulses nada.",
                    "hecho": "No pulsas ninguno. Pasan los segundos. «Admitido», dice la puerta, conmovida."},
                "a": {"nombre": "Gatera de los convencidos", "arte": ["grieta", 54, 34], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "Hay que agacharse. Un cartel dice: «usted ya sabía a lo que venía».", "hecho": "Entras gateando, con las ideas claras y las rodillas sucias."},
            },
            "visto": {"nombre": "Urna en reflexión", "arte": ["caja", 60, 60],
                "texto": "Los trescientos votos están dentro, ordenados por letra bonita. La pregunta era: «¿Hacemos caso a la urna?».",
                "ojo": "Una urna con miedo a mandar. Es la primera."},
            "decide": "da", "logro": "Los trescientos votos se han contado.", "ia": "Has decidido por trescientos. Mañana no sabrás qué calcetín ponerte.",
            "fin": [
                {"digo": "Ha salido que sí: haced caso a la urna.", "responde": "¿A la urna? ¿A una caja? Bueno. Peores hemos tenido. ¡Que hable la caja!",
                    "luego": "La urna gobierna desde esta mañana. No ha dicho nada. Sube en las encuestas.", "razas": {"mohocrata": 4}},
                {"digo": "Empate. Exacto. Qué cosas.", "responde": "¡Empate! ¡Entonces hay que repetir! ¡Otros catorce años! ¡Qué alegría más grande!",
                    "luego": "Hemos votado la fecha de la repetición. Empate.", "razas": {"mohocrata": 3, "plegado": -1}, "pieza": True},
            ],
        },
    ],
    "archivo": [
        {
            "id": "recuerdo", "nombre": "El expediente que se borra", "muro": "archivador",
            "plano": """
##############
#..#...#.....#
#..#...#.....#
#......#..X..#
#......#.....#
####...#.....#
   #...##...## 
   #........#  
   #........#  
   ##DDD#####  
G     b        
          a    
""",
            "da": {"nombre": "Auxiliar Bisel (Plegado)", "raza": "plegado",
                "hola": "Buenos días. Disculpe, ¿nos hemos presentado? Lo tenía apuntado y se está borrando.",
                "pregunta": "¿Qué se está borrando?",
                "cuenta": "Mi expediente. Cada día falta una línea: ayer se borró mi cuñado. No me quejo. Pero hoy le toca a mi nombre. El archivador se abre con mi firma y ya no sé cuál es. La practiqué muchas veces en un papel secante, por ahí.",
                "vale": "Gracias, persona. ¿Persona? Lo apunto."},
            "cosas": {
                "a": {"nombre": "Papel secante", "arte": ["acta", 48, 52], "hecho": "Cuarenta firmas al revés. Todas idénticas. Este señor no se divertía nunca."},
                "b": {"nombre": "Libro de firmas", "arte": ["etiqueta", 50, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "Firmas con una cruz. «Aquí las cruces van en Defunciones», dice el libro.", "hecho": "Copias la firma del secante. El libro la compara con lupa y te trata de usted."},
            },
            "visto": {"nombre": "Expediente medio vacío", "arte": ["acta", 54, 60],
                "texto": "La tinta es zumo de limón. El propio Bisel lo escribió así «por si algún día quería empezar de cero». Se le olvidó que lo había hecho.",
                "ojo": "Se puso fecha de caducidad y no se avisó. Este tiene tu organización."},
            "decide": "da", "logro": "El expediente ya no se borra.", "ia": "Borrarse a uno mismo por descuido. Tú lo haces a golpes y es menos elegante.",
            "fin": [
                {"digo": "Se llama Bisel. Tenga, repáselo con tinta de la buena.", "responde": "Bisel. Suena a esquina bien hecha. Lo escribo ya. Y al cuñado… al cuñado lo dejo para mañana.",
                    "luego": "Soy Bisel. Lo pone aquí, aquí y aquí. Encantado otra vez.", "razas": {"plegado": 4}},
                {"digo": "Quería empezar de cero. Aproveche.", "responde": "¿Yo quería eso? Qué atrevido. Pues entonces me llamo… Ernesto. Y me gustan las curvas.",
                    "luego": "Ernesto, para servirle. Hoy he archivado algo torcido. No se lo diga a nadie.", "razas": {"plegado": -2, "jubilado": 2}, "pieza": True},
            ],
        },
        {
            "id": "silencio", "nombre": "La biblioteca que manda callar", "muro": "papel",
            "plano": """
 ############ 
##..#....#..##
#...#....#...#
#............#
#.....N......#
#............#
##..........##
 #####DD##### 
     b     G  
 a            
""",
            "da": {"nombre": "Don Casquete (Jubilado)", "raza": "jubilado",
                "hola": "(Mueve la boca. No suena nada. Señala su garganta y luego la sala de lectura, muy enfadado.)",
                "pregunta": "¿Se ha quedado sin voz?",
                "cuenta": "(Escribe en un papel: «TOSÍ. Me la requisaron. La bibliotecaria la tiene en un sobre. Para entrar no se puede hacer NI UN RUIDO. Póngase algo en las bisagras».)",
                "vale": "(Le das la mano. Suena menos que nada.)"},
            "cosas": {
                "a": {"nombre": "Bote de aceite", "arte": ["aceite", 40, 48], "hecho": "Aceite de bisagra. Suave, callado, sin opiniones."},
                "b": {"nombre": "Bisagras chismosas", "arte": ["placa", 48, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "Rozas la puerta. Ñi. Dentro, treinta personas pasan página a la vez, a mala idea.", "hecho": "La puerta se abre tan callada que dudas de que exista."},
            },
            "dentro": {"nombre": "Doña Margen, bibliotecaria", "raza": "plegado",
                "hola": "(Muy bajito) Tiene usted cuatro brazos y ninguno está en los labios.",
                "pregunta": "(Muy bajito) ¿Dónde guarda las voces?", "cuenta": "(Muy bajito) En el sobre de «T», de toses. Hay treinta y una. Por las noches las abro un poco, para oír a alguien. Es un trabajo muy callado este.",
                "vale": "(Muy bajito) Sigo mirando."},
            "decide": "dentro", "logro": "Las voces del sobre tienen destino.", "ia": "Un sitio donde está prohibido hablar. ¿Podemos quedarnos? Tú. ¿Puedes quedarte tú?",
            "fin": [
                {"digo": "Devuélvalas y ponga una hora al día para toser.", "responde": "¿Una hora de ruido? ¿Con gente? ¿De seis a siete? …Pondré sillas.",
                    "luego": "¡De seis a siete se puede gritar! Ayer cantaron. Fatal. Precioso.", "otro": "¡PERDONE EL TONO, ES QUE LA ESTRENO! ¡GRACIAS!",
                    "razas": {"jubilado": 4, "plegado": 2}},
                {"digo": "Quédeselas. A mí me vale con el sobre de «P», de piezas.", "responde": "(Muy bajito) Sección de Miembros, segunda balda. No haga ruido al montárselo.",
                    "luego": "(Muy bajito) Esta noche he abierto la número doce. Dice «perdón, perdón». Encantadora.", "otro": "(Escribe: «NO HAY PRISA. YA CASI NO DISCUTO CON NADIE. MI MUJER ESTÁ ENCANTADA».)",
                    "razas": {"plegado": 3, "jubilado": -3}, "pieza": True},
            ],
        },
    ],
    "ultima_ruta": [
        {
            "id": "perro", "nombre": "El buzón que muerde", "muro": "caja",
            "plano": """
###   ##   ###
#.#####.####.#
#............#
#............#
##....N.....##
 #..........# 
 ##........## 
  ###DDD####  
      b     G
  a           
""",
            "da": {"nombre": "Sello Urgente (Manada)", "raza": "manada",
                "hola": "Diecisiete cartas le llevo echadas. Y tres dedos.",
                "pregunta": "¿A quién?",
                "cuenta": "Al buzón del patio. Era un buzón normal y ahora muerde. Lo hemos encerrado con paquetes. Si le llevas algo que huela a carta de amor, se ablanda: mis compañeros dicen que solo recibe facturas.",
                "vale": "Ten cuidado. Empieza por los meñiques."},
            "cosas": {
                "a": {"nombre": "Carta perfumada sin dirección", "arte": ["etiqueta", 48, 38], "hecho": "«Para quien la necesite». Huele a violetas y a que alguien se rindió."},
                "b": {"nombre": "Rendija de la puerta", "arte": ["placa", 48, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "Metes la mano. Clac. La sacas entera de milagro: tenías otras.", "hecho": "Pasas la carta por la rendija. Al otro lado se oye un ronroneo de lata."},
            },
            "dentro": {"nombre": "El buzón", "raza": "maquina", "arte": ["terminal", 60, 76],
                "hola": "Gruñe con la tapa. Tiene la boca llena de facturas y los ojos, si los tuviera, llorosos.",
                "pregunta": "Mirarle dentro, con cuidado.", "cuenta": "Mil doscientas facturas, un folleto de alfombras y ni una carta. En el fondo, escrito con óxido: «¿Y para mí?».",
                "vale": "Sacar la mano despacio."},
            "decide": "dentro", "logro": "El buzón ha dejado de morder.", "ia": "Muerde porque nadie le escribe. Yo hago lo mismo contigo, pero con palabras.",
            "fin": [
                {"digo": "Escribirle una postal: «Hola. ¿Qué tal todo?»", "responde": "Se la traga. Silencio. Levanta la banderita. La baja. La levanta. No para.",
                    "luego": "Tiene la postal pegada por dentro. La enseña cuando pasas.", "otro": "¡Ya no muerde! Ahora escupe respuestas. Me ha preguntado por mi madre.",
                    "razas": {"manada": 4}},
                {"digo": "Vaciarle las facturas en el buzón de los Grux.", "responde": "Escupe mil doscientas facturas de golpe. Suspira. Pesa la mitad y se le nota.",
                    "luego": "Está ligero. Se balancea un poco con el viento.", "otro": "Los Grux han recibido mil doscientas facturas. Las están pagando por orgullo. Toma, tu parte.",
                    "razas": {"manada": 3, "grux": -4}, "pieza": True},
            ],
        },
        {
            "id": "destinatario", "nombre": "La casa del último destinatario", "muro": "ladrillo",
            "plano": """
  ########  
 ##......## 
##........##
#....X.....#
#..........#
#..........#
#####..#####
    #DD#    
      b   G 
  a         
""",
            "da": {"nombre": "Cartero Hocico Largo (Manada)", "raza": "manada",
                "hola": "Es la última puerta de la última ruta. Llevo dos meses delante. No me atrevo.",
                "pregunta": "¿A qué no te atreves?",
                "cuenta": "A llamar. Si entrego, se acaba la ruta. ¿Y luego qué soy? ¿Un perro con zapatos? Encima dentro hay luz. El timbre no funciona de día: es una casa de costumbres. O la ventana, que cierra mal.",
                "vale": "Llama tú. Yo miro para la derecha."},
            "cosas": {
                "b": {"nombre": "Timbre con costumbres", "arte": ["panel", 44, 52], "cuando": ["night"], "pone": ["D"],
                    "falta": "Un cartelito: «Se recibe de noche. De día estamos siendo una casa».", "hecho": "Ding. Dong. Una pausa. Dang. La puerta se abre con mucha ceremonia."},
                "a": {"nombre": "Ventana que cierra mal", "arte": ["grieta", 50, 40], "pone": ["D"], "ruido": 1200,
                    "hecho": "Empujas la ventana, cae un tiesto, ladra media zona y alguien abre la puerta «para acabar antes»."},
            },
            "visto": {"nombre": "Mesa puesta", "arte": ["cafetera_que_solo_hace_te", 60, 66],
                "texto": "Dos tazas. Una nota: «Para quien traiga el paquete. Siéntese, vendrá cansado». La fecha es de hace sesenta años.",
                "ojo": "Alguien esperaba al cartero. No al paquete. Al cartero."},
            "decide": "da", "logro": "La última puerta ya no está cerrada.", "ia": "Tener miedo de llegar. Eso sí que no te pasa: tú llegas siempre, y rompes algo.",
            "fin": [
                {"digo": "Entra. Hay una taza para ti.", "responde": "¿Para mí? ¿Con platito? …Nunca me había invitado nadie. Se me ha caído el paquete. Da igual, ¿no?",
                    "luego": "Me he sentado. Es una silla normal. Es lo mejor que me ha pasado.", "razas": {"manada": 4}},
                {"digo": "No hay nadie. Sigue buscando, la ruta continúa.", "responde": "¿Continúa? ¡CONTINÚA! ¡Todo recto y a la derecha! ¡Gracias! ¡Quédate con las propinas!",
                    "luego": "¿Otra vez esta casa? Qué curioso. Sigo ruta.", "razas": {"manada": 2}, "pieza": True},
            ],
        },
    ],
    "camara": [
        {
            "id": "aplauso", "nombre": "El aplauso que no para", "muro": "altavoz",
            "plano": """
    ######    
  ###....###  
 ##........## 
##....##....##
#.....##.....#
#............#
#.....X......#
##..........##
 ####DDD#####  
      b      G 
  a      c    
""",
            "da": {"nombre": "Bis Primero (Eco)", "raza": "eco",
                "hola": "…plas. Plas, plas. ¿Lo oyes? Yes.",
                "pregunta": "¿Quién aplaude?",
                "cuenta": "…aplaude. Nadie. Estornudé en el escenario y la sala aplaudió. Hace un año. No ha parado. Ado. Para entrar hay que apagar los dos altavoces: primero el que susurra, que avisa al otro. Otro.",
                "vale": "Gracias, gracias. Acias."},
            "cosas": {
                "a": {"nombre": "Altavoz que susurra", "arte": ["altavoz_que_solo_reproduce_silencio", 54, 60], "cuando": ["crouch"],
                    "falta": "Te oye venir: «eh, que viene, que viene». Habrá que ir más bajito.", "hecho": "Le pones un calcetín. Susurra algo sobre el calcetín."},
                "c": {"nombre": "Altavoz que grita", "arte": ["altavoz_que_solo_reproduce_silencio", 54, 60], "pide": ["a"],
                    "falta": "El que susurra le avisa y grita: «¡NO ESTOY!».", "hecho": "Nadie le ha avisado. Se apaga a mitad de un «¡EH!»."},
                "b": {"nombre": "Puerta del escenario", "arte": ["panel", 48, 56], "pide": ["c"], "pone": ["D"],
                    "falta": "Con los altavoces encendidos, la puerta cree que ya ha empezado la función.", "hecho": "Silencio en la entrada. La puerta te deja pasar, como si fueras el artista."},
            },
            "visto": {"nombre": "Marca en el escenario", "arte": ["placa", 60, 40],
                "texto": "El aplauso da vueltas a la columna y vuelve a empezar. Cada vez que alguien sonríe, coge fuerza. Le gusta gustar.",
                "ojo": "Aplausos gratis. Saluda. Venga, saluda. No tendrás otra."},
            "decide": "da", "logro": "El aplauso ha encontrado su sitio.", "ia": "Un año de ovación por un estornudo. Yo te salvo la vida a diario y nada.",
            "fin": [
                {"digo": "Sal y haz una reverencia. Está esperando eso.", "responde": "…¿reverencia? (Se inclina. El aplauso sube, sube, y se apaga satisfecho.) …oh. Oh.",
                    "luego": "…silencio. Qué solo suena. Voy a ver si estornudo. Udo.", "razas": {"eco": 4}},
                {"digo": "Embotéllalo y véndelo a la Manada.", "responde": "…vende. A la Manada nunca le aplauden. ¡Nunca! ¡Unca!",
                    "luego": "…vendidos cuarenta frascos. Los reparten aplaudiendo. Endo.", "razas": {"manada": 4, "eco": 1}, "pieza": True},
            ],
        },
        {
            "id": "nota", "nombre": "La nota que falta", "muro": "tubo",
            "plano": """
######  ######
#....####....#
#............#
##....N.....##
 #..........# 
##..........##
#............#
#....#dd#....#
######  ######
              
  G     a   b 
""",
            "da": {"nombre": "Coro Quinto (Eco)", "raza": "eco",
                "hola": "Do, re, mi… (hueco incómodo) …sol. Ol.",
                "pregunta": "¿Y el fa?",
                "cuenta": "…fa. Se fue. Era un Eco pequeño y siempre le tocaba lo mismo. Se ha metido en el órgano y no sale. El órgano se abre soplando, y ninguno podemos: soplamos y sale nuestra voz. Oz.",
                "vale": "Do, re, mi… ay."},
            "cosas": {
                "a": {"nombre": "Fuelle del órgano", "arte": ["generador", 54, 56], "pone": [], "hecho": "Pisas el fuelle con dos pies y dos codos. El órgano coge aire, por fin."},
                "b": {"nombre": "Tubo de la puerta", "arte": ["antena", 40, 70], "pide": ["a"], "pone": ["d"], "ruido": 900,
                    "falta": "Soplas. Sale un pitido triste. Al órgano le falta aire.", "hecho": "¡FUUUUU! Suena todo menos el fa. La puerta se abre del susto."},
            },
            "dentro": {"nombre": "Fa", "raza": "eco", "arte": ["res://art/shared/eco.svg", 52, 52],
                "hola": "…no. No voy a decirlo. Cirlo.",
                "pregunta": "¿Por qué te fuiste?", "cuenta": "…fuiste. Veinte años diciendo «fa». Ni «fe», ni «fi». Yo tengo más cosas dentro. Una vez dije «farola» y me miraron mal. Mal.",
                "vale": "Tómate tu tiempo."},
            "decide": "dentro", "logro": "El coro vuelve a sonar. A su manera.", "ia": "Quiere decir más de una sílaba. Contigo tendría un futuro: tampoco pasas de dos.",
            "fin": [
                {"digo": "Vuelve y di «farola» cuando te toque.", "responde": "…¿farola? ¿Entera? ¿Con público? …Fa. ¡Farola! ¡Rola!",
                    "luego": "¡Farola! ¡Faisán! ¡Fascículo! …qué a gusto. Usto.", "otro": "Do, re, mi, FAROLA, sol. …no está mal. Nada mal. Al.",
                    "razas": {"eco": 4}},
                {"digo": "Quédate ahí. Yo canto el fa.", "responde": "…¿tú? A ver. …Uf. Bueno. Tienes ganas. Toma, para que te ayude a respirar. Irar.",
                    "luego": "…hoy he dicho «fuente». Solo. Para mí. Mí.", "otro": "Do, re, mi, …¿qué ha sido eso? ¿Eras tú? …Ú. Gracias. Creo.",
                    "razas": {"eco": 2}, "pieza": True},
            ],
        },
    ],
}
