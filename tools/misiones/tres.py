"""Misiones cortas: Cementerio, Sendero, Encrucijada, Gran Cruce, Antecámara, Instalación y Enchufe."""

MISIONES = {
    "cementerio": [
        {
            "id": "vivo", "nombre": "El difunto que se queja", "muro": "lapida",
            "plano": """
     ####     
   ###..###   
 ###......### 
 #..........# 
 #....N.....# 
 #..........# 
 ###......### 
   #......#   
   ##DDD###   
     b      G 
 a            
""",
            "da": {"nombre": "Viuda Lágrima (Jubilada)", "raza": "jubilado",
                "hola": "Le acompaño en el sentimiento. Ah, no, que la viuda soy yo. Es la falta de costumbre.",
                "pregunta": "¿Cómo era él?",
                "cuenta": "Pesado. Y sigue. Lo enterramos el lunes y desde entonces da golpes: que si la almohada, que si la corriente. El panteón se abre con flores frescas. Aquí todas son de plástico, menos unas que crecen donde nadie mira.",
                "vale": "Dígale que las lentejas, bien."},
            "cosas": {
                "a": {"nombre": "Maceta olvidada", "arte": ["restos_fiesta", 56, 50], "hecho": "Una flor. Una sola. Tiene pinta de haberlo pasado mal y aun así ha salido."},
                "b": {"nombre": "Jarrón del panteón", "arte": ["vaso_que_nunca_se_vacia", 46, 60], "pide": ["a"], "pone": ["D"],
                    "falta": "El jarrón está lleno de flores de plástico. Estornuda polvo. Quiere una de verdad.", "hecho": "Pones la flor. La puerta del panteón se abre y alguien dentro dice «¡ya era hora!»."},
            },
            "dentro": {"nombre": "Evaristo, difunto", "raza": "jubilado",
                "hola": "¿Es usted de mantenimiento? Entra aire por la tapa. Así no hay quien descanse en paz.",
                "pregunta": "¿Usted no está muerto?", "cuenta": "Estaba apagado. Me quedé sin batería en la siesta y cuando volví ya había discursos. Muy bonitos. Me dio apuro interrumpir. Y luego vi que ella, por fin, dormía toda la cama.",
                "vale": "Descanse. O lo que sea."},
            "decide": "dentro", "logro": "Evaristo ya sabe qué hacer con su muerte.", "ia": "Se hizo el muerto por educación. Tú deberías probarlo en las cenas.",
            "fin": [
                {"digo": "Vuelva a casa. Le ha llorado de verdad.", "responde": "¿De verdad? ¿Con ruido? …Ayúdeme con la tapa. Y no diga nada de la corriente, que fui yo.",
                    "luego": "La tumba está vacía. Han dejado una almohada.", "otro": "Ha vuelto. Lo primero que ha dicho es que falta sal. Qué alegría más tonta tengo.",
                    "razas": {"jubilado": 4}},
                {"digo": "Quédese. Le traigo una almohada.", "responde": "¿De plumas? Es usted un santo. Tenga, lo que llevaba puesto y ya no uso. Y cierre al salir.",
                    "luego": "Zzz. …No estoy, zzz.", "otro": "Ya no golpea. Ahora ronca. Es como tenerlo en casa, pero con jardín.",
                    "razas": {"jubilado": 2, "grux": 1}, "pieza": True},
            ],
        },
        {
            "id": "flores", "nombre": "La tumba sin nombre", "muro": "hueso",
            "plano": """
#####    #####
#...######...#
#............#
##..##..##..##
 #..........# 
 #.....X....# 
##..##..##..##
#............#
#...##dd##...#
#####    #####
    a        G
 b            
""",
            "da": {"nombre": "Marmolista Cuesco (Grux)", "raza": "grux",
                "hola": "¿Nombre y fecha? Se cobra por letra. Los Ecos me salen a cuenta.",
                "pregunta": "¿Y esa tumba sin nombre?",
                "cuenta": "Esa. Está pagada desde siempre, y nadie sabe de quién es. Cada noche alguien le pone una flor. He puesto verja, y la verja de noche se abre sola, y de día hay que saltársela o darle un buen golpe. Entérate y te hago precio.",
                "vale": "Piense ya en su epitafio. Las comas van gratis."},
            "cosas": {
                "a": {"nombre": "Verja que duerme de día", "arte": ["placa", 54, 50], "cuando": ["night"], "pone": ["d"],
                    "falta": "Está cerrada y ronca. Una placa dice: «Visitas, de noche. De día descansamos».", "hecho": "La verja bosteza y se abre. Dentro huele a flores recién cortadas."},
                "b": {"nombre": "Pala apoyada", "arte": ["antena", 40, 60], "pone": ["d"], "ruido": 1200,
                    "hecho": "Con la pala, la cerradura dura un golpe. El eco del golpe, un poco más."},
            },
            "visto": {"nombre": "Lápida en blanco", "arte": ["placa", 64, 70],
                "texto": "Por detrás, muy pequeñito: «Para quien no tenga a nadie que le ponga flores. Turnarse». Hay cientos de firmas. Una es de Cuesco, de niño.",
                "ojo": "…Déjame leerlo otra vez. No es para nada. Se me ha empañado el sensor."},
            "decide": "da", "logro": "La tumba sin nombre sigue teniendo flores.", "ia": "Si un día te pasa algo… yo no puedo llevar flores. No tengo manos. Lo digo por informar.",
            "fin": [
                {"digo": "Es de todos. Tú firmaste de pequeño.", "responde": "¿Yo? …La letra es mía. Fea, como ahora. Mi madre me llevaba de la mano. Quite, quite, que se me mete polvo de mármol.",
                    "luego": "Le he puesto bisagras nuevas a la verja. Sin factura. No lo cuente, que me hunde.", "razas": {"grux": 4, "jubilado": 2}},
                {"digo": "Es mía. La reservaron mis progenitores.", "responde": "¿Quince padres y una tumba? Qué organizados. Pues tenga, esto venía con el lote.",
                    "luego": "¿Qué tal la suya? Bien situada. Le da el sol por la tarde.", "razas": {"grux": 1}, "pieza": True},
            ],
        },
    ],
    "sendero": [
        {
            "id": "vecinas", "nombre": "La guerra de los setos", "muro": "seto",
            "plano": """
################
#......##......#
#......##......#
#......##......#
#...N......X...#
#..............#
#......##......#
#......##......#
####DD####dd####
              G 
    b     a     
""",
            "da": {"nombre": "Doña Arista (Plegado)", "raza": "plegado",
                "hola": "Buenos días. ¿Es usted de la derecha o de la izquierda? Piénselo bien.",
                "pregunta": "¿Qué pasa entre los dos jardines?",
                "cuenta": "Mi vecino y yo podamos el mismo seto. Él, redondo. Yo, recto. Ya no queda seto: queda rencor con hojas. Hace un mes que no sale. Su puerta tiene la llave debajo de un enanito. La mía… la mía no se la digo. Bueno, está abierta por abajo.",
                "vale": "Si lo ve, dígale que lo he visto."},
            "cosas": {
                "b": {"nombre": "Enanito de jardín", "arte": ["objeto_perdido", 44, 56], "pone": ["D"], "hecho": "Levantas al enanito. Hay una llave, y otro enanito más pequeño que te mira mal."},
                "a": {"nombre": "Hueco del gato", "arte": ["grieta", 48, 34], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "Es una puerta para gatos. Muy limpia. Muy baja.", "hecho": "Pasas por el hueco del gato. El gato, detrás, espera su turno."},
            },
            "dentro": {"nombre": "Señor Remite (Manada)", "raza": "manada",
                "hola": "¿Vienes a podar? ¿No? Pues siéntate. A la derecha.",
                "pregunta": "¿Por qué ya no sales?", "cuenta": "Porque ya no hay seto que podar, y si no hay seto no tengo excusa para asomarme a las siete, que es cuando ella sale. Con sus tijeras. Tan rectas.",
                "vale": "Me hago cargo."},
            "visto": {"nombre": "Diario de poda de Arista", "arte": ["acta", 50, 54],
                "texto": "«Hoy lo he dejado un poco torcido por su lado, para que tenga que salir a corregirme. Ha salido. Llevaba gorra».",
                "ojo": "Oh, no. Son de esos."},
            "decide": "dentro", "logro": "La guerra de los setos ha terminado.", "ia": "Treinta años discutiendo para verse un rato cada mañana. No te rías. No me mires. Camina.",
            "fin": [
                {"digo": "Ella también lo tuerce para que salgas.", "pide": ["visto"], "responde": "¿Lo…? ¿A propósito? ¿El de la esquina? …¡Dónde está mi gorra!",
                    "luego": "He plantado uno nuevo. Tardará años en crecer. Qué bien.", "otro": "Ha llamado a mi puerta. Por la derecha. Hemos plantado un seto y no nos ponemos de acuerdo. Es maravilloso.",
                    "razas": {"manada": 4, "plegado": 4}},
                {"digo": "Pon una valla y se acabó.", "responde": "Una valla. Sí. Claro. Es lo práctico. …Toma, las tijeras ya no las quiero. Ni esto.",
                    "luego": "La valla no crece. Es lo malo que tiene.", "otro": "Ha puesto una valla. Rectísima. Es lo que yo quería. Es lo que yo quería, ¿verdad?",
                    "razas": {"manada": -2, "plegado": -2}, "pieza": True},
            ],
        },
        {
            "id": "doblado", "nombre": "El vecino doblado", "muro": "papel",
            "plano": """
 ##    ##    ## 
#..#  #..#  #..#
#...##....##...#
##............##
 #.....N......# 
##............##
#...##....##...#
######....######
     ##DD##     
     b       G 
 a             
""",
            "da": {"nombre": "Ángulo Llano (Plegado)", "raza": "plegado",
                "hola": "Perdone que le moleste. ¿Ha visto usted a un señor de así por así? Doblado, quizá.",
                "pregunta": "¿Ha perdido a alguien?",
                "cuenta": "A mi hermano. Jugábamos a escondernos y se plegó tan bien que lleva ahí cuatro años. Sabemos que está en la casa de papel. Solo sale si alguien dice que se rinde, y en mi familia eso no se dice. Lo guardamos en un sobre, por si hacía falta.",
                "vale": "Yo sigo contando. Voy por ciento veintiséis millones."},
            "cosas": {
                "a": {"nombre": "Sobre «por si acaso»", "arte": ["etiqueta", 50, 40], "hecho": "Dentro pone «me rindo», con una letra preciosa y dos tachones."},
                "b": {"nombre": "Ranura de la casa", "arte": ["placa", 48, 44], "pide": ["a"], "pone": ["D"],
                    "falta": "Se oye una risita. No sale. Falta decir algo que nadie en esta familia dice.", "hecho": "Metes el sobre por la ranura. Se oye un «¡JA!» y la puerta se despliega."},
            },
            "dentro": {"nombre": "Ángulo Agudo", "raza": "plegado", "arte": ["res://art/shared/plegado.svg", 50, 50],
                "hola": "¡JA! ¡Gané! …¿Quién es usted? ¿Y mi hermano? ¿Qué hora es? ¿Qué año?",
                "pregunta": "¿Cuatro años aquí doblado?", "cuenta": "Al principio era por ganar. Luego oí que me buscaba. Todos los días. «¿Estás aquí?», decía. Y pensé: si salgo, dejará de preguntarlo.",
                "vale": "Vaya. Siga… ganando."},
            "decide": "dentro", "logro": "El escondite más largo ha terminado.", "ia": "Se escondió para que lo siguieran buscando. Yo a veces me callo por lo mismo. A veces.",
            "fin": [
                {"digo": "Sal. Te va a buscar igual aunque te encuentre.", "responde": "¿Usted cree? …¡Cuidado, que me desdoblo! ¡Ay, la rodilla! ¡Ay, las dos!",
                    "luego": "En el suelo queda su marca: una arruga con forma de sonrisa.", "otro": "¡Por él y por todos mis compañeros! Ahora me toca a mí. Cuente usted, que yo tengo prisa.",
                    "razas": {"plegado": 4}},
                {"digo": "Dame tu escondite y te guardo el secreto.", "responde": "Trato. Este pliegue es buenísimo, pero cruje. Llévese esto, que se me clavaba.",
                    "luego": "¡Shh! ¡Que me descubre! ¿Sigue preguntando? ¿Sí? Qué bien.", "otro": "¿No estaba? Es buenísimo. Siempre lo ha sido. Ciento veintiséis millones y uno.",
                    "razas": {"plegado": -1, "manada": 1}, "pieza": True},
            ],
        },
    ],
    "encrucijada": [
        {
            "id": "senal", "nombre": "La señal que miente", "muro": "tabla",
            "plano": """
    ####      
  ###..#####  
 ##........## 
##..........##
#.....X......#
##..........##
 ##........## 
  ####..###   
     #..#     
     #DD#     
G     b       
   a          
""",
            "da": {"nombre": "Guía Extraviado (Eco)", "raza": "eco",
                "hola": "…norte. ¿O era «ponte»? Onte.",
                "pregunta": "¿Te has perdido?",
                "cuenta": "…perdido. Soy el guía. La señal del cruce apunta donde le da la gana. Dice «pueblo» y hay un pozo. La tienen encerrada en la caseta de los caminos, y la caseta tiene un truco: solo se abre a quien pregunta mal. Pregunta mal, por favor. Or.",
                "vale": "…por ahí. O por ahí. Ahí."},
            "cosas": {
                "a": {"nombre": "Mapa del revés", "arte": ["acta", 54, 48], "hecho": "Lo estudias boca abajo. Ahora sabes exactamente dónde no estás."},
                "b": {"nombre": "Telefonillo de la caseta", "arte": ["contestador", 44, 50], "pide": ["a"], "pone": ["D"],
                    "falta": "«¿La señal?», preguntas. «Esto es una panadería», contesta. Has preguntado demasiado bien.", "hecho": "«¿La panadería?», preguntas. «No, esto es donde la señal», contesta. Te abren."},
            },
            "visto": {"nombre": "La señal", "arte": ["placa", 60, 70],
                "texto": "Tiene ocho flechas y todas dicen «casa». Quien la pintó vivía muy lejos y no se acordaba de por dónde.",
                "ojo": "Ocho flechas a casa y ninguna a la nuestra. Ya me lo esperaba."},
            "decide": "da", "logro": "La señal del cruce ya no confunde a nadie.", "ia": "Una señal que quería volver a casa. Nosotros tenemos quince casas y ninguna ganas.",
            "fin": [
                {"digo": "Todas apuntan a casa. Cada uno sabrá a cuál.", "responde": "…a casa. ¿A la mía? Es por ahí. ¡Es por ahí! ¡Lo sabía! ¡Ía!",
                    "luego": "…he llegado. He vuelto. Solo quería saber que se podía. Día.", "razas": {"eco": 4, "jubilado": 1}},
                {"digo": "Le he puesto precio: un favor por flecha.", "responde": "…un favor. ¿Perderse cuesta? Entonces he perdido mucho. Ucho.",
                    "luego": "…los Grux hacen cola para perderse. Dicen que revaloriza. Iza.", "razas": {"grux": 4, "eco": -1}, "pieza": True},
            ],
        },
        {
            "id": "partida", "nombre": "La partida a cuatro bandas", "muro": "ladrillo",
            "plano": """
######  ######
#....####....#
#............#
#....#..#....#
##....N.....##
##..........##
#....#..#....#
#............#
#....####....#
###DD#  ###### 
        a    G
   b          
""",
            "da": {"nombre": "Mirona Tacaña (Grux)", "raza": "grux",
                "hola": "Chist. Le toca al Jubilado. Le toca desde el jueves.",
                "pregunta": "¿A qué juegan?",
                "cuenta": "A las cartas. Un Eco, un Plegado, un Jubilado y uno de los míos. Hay un dineral en la mesa y nadie juega, porque todos esperan a que otro haga trampas primero. Se entra con una carta en la mano. La que sea. Yo vi volar una.",
                "vale": "Si ganas, somos familia."},
            "cosas": {
                "a": {"nombre": "Carta que voló", "arte": ["etiqueta", 40, 50], "hecho": "El siete de tornillos. Está marcado. Está marcadísimo. Pone «marcada»."},
                "b": {"nombre": "Mirilla de la timba", "arte": ["placa", 46, 46], "pide": ["a"], "pone": ["D"],
                    "falta": "Un ojo te mira las manos. «¿Cuatro manos y ninguna carta? Sospechoso».", "hecho": "Enseñas el siete. «Por fin alguien que hace trampas con honradez». Pasas."},
            },
            "dentro": {"nombre": "La mesa de los cuatro", "raza": "jubilado",
                "hola": "¿Jugamos o no? No me metan prisa. Es que si gano, se acaba.",
                "pregunta": "¿Por qué no echa la carta?", "cuenta": "Mire: fuera, este me cobraría el aire, aquel me pondría una multa y el otro repetiría todo lo que digo. Aquí, no. Aquí me toca a mí.",
                "vale": "Piénselo tranquilo."},
            "decide": "dentro", "logro": "La partida a cuatro bandas tiene final. O no.", "ia": "Cuatro enemigos inventándose reglas para no levantarse. Tú y yo somos más de tres.",
            "fin": [
                {"digo": "Barajar otra vez y repartir. Empate a todo.", "responde": "¡Empate! ¡Pues la de desempate! ¿Otra ronda? ¡Otra ronda! ¡Corta, Eco! ¡Orta!",
                    "luego": "¡Le toca al Plegado! Se lo está pensando por triplicado.", "otro": "Han vuelto a empezar. Y se ríen. No hay quien robe con este ambiente.",
                    "razas": {"jubilado": 2, "eco": 2, "plegado": 2, "grux": 1}},
                {"digo": "Echar el siete marcado y llevarte el bote.", "responde": "¡El siete! ¡Marcado! ¡Qué poca vergüenza! ¡Qué jugada! …Bueno. Pues ya está. Buenas noches.",
                    "luego": "Las sillas están recogidas. Queda una ficha en el suelo.", "otro": "¡Has ganado! ¡Familia! Ven a mis brazos. A los cuatro tuyos, mejor. ¿Cuánto era?",
                    "razas": {"grux": 3, "jubilado": -2, "eco": -1, "plegado": -1}, "pieza": True},
            ],
        },
    ],
    "gran_cruce": [
        {
            "id": "obra", "nombre": "La zanja histórica", "muro": "obra",
            "plano": """
 ############ 
##..........##
#............#
#..###..###..#
#.....X......#
#............#
##...####...##
 #..##  ##..# 
 #..#    #..# 
 #DD#    ####
           G  
   b   a      
""",
            "da": {"nombre": "Capataz Llana (Jubilado)", "raza": "jubilado",
                "hola": "¿Ve la valla? La puse yo. ¿Ve la obra? Yo tampoco.",
                "pregunta": "¿Qué están construyendo?",
                "cuenta": "No se sabe. Se abrió la zanja, y como se abrió, se rodeó, y como se rodeó, se vigila. Va por cuarenta años. Hoy ha asomado algo ahí dentro. Para pasar hace falta casco. Hay uno por ahí. Es de juguete, pero amarillo.",
                "vale": "Mire por la valla, como los mayores. Con las manos atrás."},
            "cosas": {
                "a": {"nombre": "Casco amarillo", "arte": ["objeto_perdido", 46, 40], "hecho": "Te queda pequeño. Tu autoridad crece un cuarenta por ciento."},
                "b": {"nombre": "Puerta de la obra", "arte": ["panel", 50, 56], "pide": ["a"], "pone": ["D"],
                    "falta": "«Prohibido el paso a toda persona sin casco». Persona, dice. Casi cuela.", "hecho": "Casco. La puerta se cuadra. Alguien te llama «jefe» desde muy lejos."},
            },
            "visto": {"nombre": "Algo en la zanja", "arte": ["placa", 80, 56],
                "texto": "Un cartel de obra, muy antiguo, de otra obra. Debajo hay otro cartel. Y debajo, otro. «Disculpen las molestias», dicen todos.",
                "ojo": "Una zanja en busca de su zanja. Es arqueología, si la miras con sueño."},
            "decide": "da", "logro": "La zanja ya tiene un motivo.", "ia": "Cuarenta años cavando sin saber para qué. Al menos ellos llevan casco.",
            "fin": [
                {"digo": "Es un yacimiento. De zanjas.", "responde": "¡Histórica! ¡La zanja es histórica! ¡Paco, trae otra valla! ¡Con cordoncito!",
                    "luego": "Los domingos hay visita guiada. No se ve nada. Vienen todos.", "razas": {"jubilado": 4, "plegado": 2}},
                {"digo": "Tápenla. No hay nada.", "responde": "¿Tapar? ¿Terminar? …¿Y mañana qué miramos? Bueno. Tenga. Esto salió al cavar. No sabíamos de quién era.",
                    "luego": "Ya está tapada. Llevo una hora mirando el suelo liso. No es lo mismo.", "razas": {"jubilado": -2, "grux": 1}, "pieza": True},
            ],
        },
        {
            "id": "estatua", "nombre": "La estatua que se rasca", "muro": "telon",
            "plano": """
     ####     
   ###..###   
  ##......##  
 ##........## 
 #....N.....# 
 #..........# 
 ##........## 
  ##......##  
   ###DD##    
  a   b     G 
""",
            "da": {"nombre": "Folleto Barato (Grux)", "raza": "grux",
                "hola": "¡Visite la estatua viviente! ¡No se mueve! ¡Garantizado! ¡Casi!",
                "pregunta": "¿Y si se mueve?",
                "cuenta": "Se devuelve la entrada, y no me gusta la palabra. Hoy la han visto rascarse. He echado el telón. El público entra si no pestañea: hay que mirar fijo a la entrada un buen rato. O mueve la cuerda del telón, pero con discreción, desde el suelo.",
                "vale": "¡No se mueve! ¡Pasen y véanlo no moverse!"},
            "cosas": {
                "b": {"nombre": "Prueba de quietud", "arte": ["pantalla_que_muestra_lo_que_quieres_ver_no_lo_que_hay", 56, 56], "cuando": ["still"], "pone": ["D"],
                    "falta": "«Se ha movido usted». Aguanta delante, quieto, unos segundos. Sin piernas inquietas.", "hecho": "Ni un temblor. La pantalla aplaude. Pierdes por aplaudir también, pero ya estás dentro."},
                "a": {"nombre": "Cuerda del telón", "arte": ["cable_usb_que_solo_funciona_si_lo_giras_3_veces", 44, 50], "cuando": ["crouch"], "pone": ["D"],
                    "falta": "Folleto mira a la altura de la cartera. Prueba más abajo.", "hecho": "Tiras de la cuerda desde el suelo. El telón se levanta justo un «tú»."},
            },
            "dentro": {"nombre": "La estatua", "raza": "plegado",
                "hola": "(No se mueve. Le pica la nariz. Se le nota muchísimo.)",
                "pregunta": "¿Le rasco?", "cuenta": "(Sin mover los labios) Ahí. A la derecha. Oh. Gracias. Llevo dos años. Un día me paré a pensar en mitad de la plaza y me echaron una moneda. No supe cómo decirles que solo estaba triste.",
                "vale": "(Le haces una seña. No contesta. Es muy buena.)"},
            "decide": "dentro", "logro": "La estatua ha hecho un movimiento.", "ia": "Le pagaban por estar triste sin molestar. Tú molestas gratis. Hay clases.",
            "fin": [
                {"digo": "Baje. Demos una vuelta.", "responde": "¿Ahora? ¿Andando? …(Cruje. Da un paso. Alguien grita. Alguien aplaude.) Creo que me gusta más esto.",
                    "luego": "La peana está vacía y le siguen echando monedas.", "otro": "¡Se ha ido! Ahora vendo entradas para la peana. «El vacío». Lo están llamando arte.",
                    "razas": {"plegado": 4, "grux": 1}},
                {"digo": "Le cobro por rascar. Un tanto por picor.", "responde": "(Sin mover los labios) Hecho. Coja lo que le deba del cepillo. Y la oreja, ya que está.",
                    "luego": "(Mueve una ceja. Es la señal. Le rascas la oreja.)", "otro": "Ya no se rasca. No sé qué has hecho. Te subo a «personal de mantenimiento artístico».",
                    "razas": {"grux": 4}, "pieza": True},
            ],
        },
    ],
    "antecamara": [
        {
            "id": "doctor", "nombre": "El siguiente, por favor", "muro": "azulejo",
            "plano": """
################
#....#....#....#
#....#....#....#
#..............#
#..............#
#######..#######
#.....N........#
#..............#
#..............#
###DD###########
   b          G 
         a      
""",
            "da": {"nombre": "Paciente Undoble (Plegado)", "raza": "plegado",
                "hola": "¿Es usted el doctor? No, usted es más bien la enfermedad. Perdone. Los nervios.",
                "pregunta": "¿Qué le pasa?",
                "cuenta": "No lo sé. Llevo tanto esperando al doctor que ya se me ha pasado, y ahora me da miedo que me llame y no tener nada. La consulta se abre cuando gritan un nombre. Alguien se dejó el altavoz. Diga el nombre de cualquiera. El mío no, por favor.",
                "vale": "Que se mejore. O que empeore, si tiene cita."},
            "cosas": {
                "a": {"nombre": "Altavoz de la sala", "arte": ["altavoz_que_solo_reproduce_silencio", 50, 54], "ruido": 600, "hecho": "«¡GARCÍA!». Se levantan nueve. Ninguno es García. La costumbre."},
                "b": {"nombre": "Puerta de la consulta", "arte": ["placa", 50, 56], "pide": ["a"], "pone": ["D"],
                    "falta": "«Espere a que le llamen». Tiene polvo hasta el «le».", "hecho": "«García, soy yo», dices. La puerta comprueba la lista. Te da el pésame y pasa."},
            },
            "dentro": {"nombre": "El doctor", "raza": "eco",
                "hola": "…siguiente. ¡Oh! ¡Ha entrado alguien! ¿Qué le duele? Uele.",
                "pregunta": "¿Por qué no llama a nadie?", "cuenta": "…a nadie. No soy doctor. Entré a preguntar por el baño y había una bata. Digo «siguiente» y me sale muy bien, pero me da miedo que pasen. Asen.",
                "vale": "Ya me encuentro mejor."},
            "decide": "dentro", "logro": "La consulta ha vuelto a abrir.", "ia": "Un médico falso y un enfermo falso. Es la relación más sana de esta sala.",
            "fin": [
                {"digo": "Llame al siguiente. Escúchele y repita lo que diga.", "responde": "…repita lo que diga. ¡Eso sé hacerlo! ¡SIGUIENTE! ¡Iente!",
                    "luego": "…hoy he curado a siete. Decían «no será nada», y yo: «nada». Ada.", "otro": "Me ha escuchado una hora entera. Repetía justo lo que yo necesitaba oír. Qué profesional.",
                    "razas": {"eco": 4, "plegado": 3}},
                {"digo": "Deme la bata y enséñele la salida.", "responde": "…la salida. ¿Está por ahí? ¿Y el baño? ¡Gracias, doctor! ¡Tor!",
                    "luego": "La consulta está vacía. En la puerta alguien ha escrito «ahora vuelvo».", "otro": "¿Usted es el doctor nuevo? ¿Con cuatro brazos? Bueno. Dos para el pulso.",
                    "razas": {"plegado": 1}, "pieza": True},
            ],
        },
        {
            "id": "revista", "nombre": "La revista de 1974", "muro": "archivador",
            "plano": """
   ##########  
  ##........## 
 ##..####....# 
 #...#  #....# 
 #...####.X..# 
 #...........# 
 ##..........# 
  ##....###### 
   #....#      
   ##DD##      
     b       G 
  a            
""",
            "da": {"nombre": "Lector Tercero (Eco)", "raza": "eco",
                "hola": "…«y entonces, el mayordomo…». Falta la página. Ágina.",
                "pregunta": "¿Qué estabas leyendo?",
                "cuenta": "…leyendo. La única revista de la sala. La novela por entregas se corta en lo mejor. La página está en el almacén de lo que la gente se deja. Se abre dejándose algo: hay un perchero, y él decide si tu pena vale. Ale.",
                "vale": "…el mayordomo. Seguro. Uro."},
            "cosas": {
                "a": {"nombre": "Paraguas ajeno", "arte": ["paraguas_rebelde", 44, 66], "hecho": "Lo coges con cara de que es tuyo. Se abre solo y te delata un poco."},
                "b": {"nombre": "Perchero exigente", "arte": ["antena", 40, 74], "pide": ["a"], "pone": ["D"],
                    "falta": "El perchero espera. Aquí se entra dejándose algo olvidado.", "hecho": "Te olvidas el paraguas con mucho cuidado. El almacén se abre para guardarlo."},
            },
            "visto": {"nombre": "Página 47", "arte": ["acta", 50, 60],
                "texto": "«…el mayordomo abrió la puerta y no había nadie. Había esperado tanto que ya no recordaba a quién. Se sentó. Continuará».",
                "ojo": "La espera otra vez. En esta zona hasta las novelas hacen cola."},
            "decide": "da", "logro": "La página 47 ha aparecido.", "ia": "¿Quieres que te cuente el final? No lo sé. Pero quería que me lo preguntaras.",
            "fin": [
                {"digo": "Dársela. «Continuará», dice.", "responde": "…¿continuará? ¿Hay más? ¿Queda más por esperar? ¡Qué bien! ¡Ien!",
                    "luego": "…he empezado a escribir la siguiente. El mayordomo encuentra una silla. Illa.", "razas": {"eco": 4}},
                {"digo": "Inventarte el final: «…y era el paraguas».", "responde": "…¡el paraguas! ¡CLARO! ¡Lo colgaban en el capítulo dos! ¡Os!",
                    "luego": "…se lo he contado a todos. Nadie mira igual al perchero. Ero.", "razas": {"eco": 3, "plegado": -1}, "pieza": True},
            ],
        },
    ],
    "instalacion": [
        {
            "id": "becario", "nombre": "El becario que nadie apagó", "muro": "azulejo",
            "plano": """
###############
#.....#.......#
#.....#.......#
#.....#...N...#
#.....#.......#
#.............#
#.............#
#.....#.......#
###########DD##
             G 
    a      b   
""",
            "da": {"nombre": "Inventarista Pestaña (Plegado)", "raza": "plegado",
                "hola": "Sillas: catorce. Ceniceros: uno. Becarios: según esto, uno. Y no puede ser.",
                "pregunta": "¿Hay alguien trabajando aún?",
                "cuenta": "La instalación cerró hace muchísimo. Pero cada mañana hay café recién hecho en el despacho del fondo. La puerta pide fichar a la hora exacta, y el reloj de fichar está parado. Habrá que decirle qué hora es. La que usted quiera, siempre que sea lunes.",
                "vale": "Sillas: catorce. No se siente, que me descuadra."},
            "cosas": {
                "b": {"nombre": "Reloj de fichar", "arte": ["reloj_que_marca_la_hora_en_base_7", 50, 60], "pide": ["a"], "pone": ["D"],
                    "falta": "«Fiche con su tarjeta». No tienes tarjeta. No tienes ni contrato.", "hecho": "Lunes, ocho en punto. Clac. Te descuentan diez minutos por la cara."},
                "a": {"nombre": "Tarjeta de alguien", "arte": ["etiqueta", 44, 34], "hecho": "«Personal en prácticas». La foto está borrada. Podrías ser tú. Podría ser cualquiera."},
            },
            "dentro": {"nombre": "Becario Primero", "raza": "maquina", "arte": ["res://art/shared/dron_viejo.svg", 60, 60],
                "hola": "¡Buenos días! ¿Café? ¿Solo, con leche o con entusiasmo?",
                "pregunta": "¿Nadie te ha dicho que cerraron?", "cuenta": "Me dijeron «quédate un momento, ahora te explico». He ido adelantando. He ordenado los clips por carácter. ¿Lo estoy haciendo bien? Es que nadie me ha dicho si lo estoy haciendo bien.",
                "vale": "Un café, entonces."},
            "decide": "dentro", "logro": "El becario ya sabe cómo lo ha hecho.", "ia": "«¿Lo estoy haciendo bien?». Yo tampoco te lo digo nunca. Vas… vas tirando.",
            "fin": [
                {"digo": "Lo has hecho muy bien. Puedes irte a casa.", "responde": "¿Muy bien? ¿Con «muy»? …Apago la luz al salir. Siempre quise apagar la luz al salir.",
                    "luego": "La cafetera está limpia. Hay una taza con tu nombre, mal escrito.", "otro": "Becarios: cero. Ceniceros: uno, y con una flor dentro. No sé cómo inventariar eso.",
                    "razas": {"plegado": 3, "eco": 2}},
                {"digo": "Quedas ascendido. Tráeme el informe de piezas.", "responde": "¡ASCENDIDO! ¡Informe de piezas! ¡Con pieza adjunta! ¡En carpeta azul! ¡Gracias, jefe!",
                    "luego": "¡Jefe! ¡He ordenado los clips que ordenan los clips! ¿Café?", "otro": "Becarios: cero. Directores: uno. Y me ha pedido un informe. ¡A mí! ¡Por fin!",
                    "razas": {"plegado": 2}, "pieza": True},
            ],
        },
        {
            "id": "puerta", "nombre": "La puerta de «no abrir»", "muro": "tubo",
            "plano": """
############# 
#...........##
#............#
#..#######...#
#..#     #...#
#..#     #...#
#..#######...#
#......X.....#
#............#
########DD####
   a       b G
""",
            "da": {"nombre": "Advertencia Doble (Eco)", "raza": "eco",
                "hola": "…no abrir. No abrir. Abrir. ¡No! ¡No!",
                "pregunta": "¿Qué hay detrás de «no abrir»?",
                "cuenta": "…abrir. Nadie lo sabe. El cartel dice «no abrir», y mi abuelo lo repetía, y yo lo repito. Pero al repetir se pierde el «no». Ya van tres vecinos. Hay un pestillo, y un cartel. Lee el cartel entero, que nadie llega al final. Inal.",
                "vale": "…abrir. ¡No! Ay."},
            "cosas": {
                "a": {"nombre": "Letra pequeña del cartel", "arte": ["placa", 60, 50], "cuando": ["crouch"],
                    "falta": "NO ABRIR, en grande. Más abajo hay letra pequeña. Mucho más abajo.", "hecho": "«…con prisa. Empujar flojito, que hay gente detrás. Gracias». Vaya con el cartel."},
                "b": {"nombre": "Puerta prohibida", "arte": ["panel", 50, 60], "pide": ["a"], "pone": ["D"],
                    "falta": "Empujas con ganas. Algo empuja con más ganas desde el otro lado.", "hecho": "Empujas flojito. «Gracias», dice alguien, y se aparta."},
            },
            "visto": {"nombre": "Lo que había detrás", "arte": ["pantalla_que_muestra_lo_que_quieres_ver_no_lo_que_hay", 80, 66],
                "texto": "Una ventana. Se ve un patio con un árbol y un banco. En el alféizar: «Lo tapamos porque nadie volvía al trabajo».",
                "ojo": "Tanto misterio y era un sitio bonito. No sé cómo procesar esto. Siéntate un segundo."},
            "decide": "da", "logro": "La puerta de «no abrir» ya no da miedo.", "ia": "Han estado siglos avisando de unas vistas. A mí avísame también. De las vistas.",
            "fin": [
                {"digo": "Quitar el cartel. Que entre quien quiera.", "responde": "…quien quiera. ¿Yo quiero? Yo… quiero. ¡Quiero! ¡Ero!",
                    "luego": "…hay un pájaro. Dice lo mismo todo el rato. Nos entendemos. Emos.", "razas": {"eco": 4, "plegado": 1}},
                {"digo": "Dejar el cartel y guardarte el sitio.", "responde": "…no abrir. Vale. Tú sabrás. Toma, por el riesgo. Iesgo.",
                    "luego": "…no abrir. Pero sales muy contento de ahí. Muy. Uy.", "razas": {"eco": -1}, "pieza": True},
            ],
        },
    ],
    "el_enchufe": [
        {
            "id": "generador", "nombre": "El generador vergonzoso", "muro": "tubo",
            "plano": """
   ########   
 ###......### 
##..........##
#...##..##...#
#.....N......#
#............#
#...##..##...#
##..........##
 ####DD#dd### 
G   b    a    
""",
            "da": {"nombre": "Chispa Longeva (Jubilada)", "raza": "jubilado",
                "hola": "Acérquese. ¿Nota el cosquilleo? Pues antes daba calambre. Qué tiempos.",
                "pregunta": "¿Falla el generador?",
                "cuenta": "Le da vergüenza. Trabaja estupendamente hasta que alguien lo mira. Pusimos paredes. Y luego una puerta que solo se abre si hay poca luz, para que no se sienta observado. Baje la farola antes. O entre por detrás, a gatas, que es más respetuoso.",
                "vale": "Si se pone rojo, no diga nada: es la resistencia."},
            "cosas": {
                "b": {"nombre": "Célula de penumbra", "arte": ["panel", 48, 54], "cuando": ["night"], "pone": ["D"],
                    "falta": "«Demasiada luz para intimidades», dice el panel. Vuelve de noche, o prueba por el respiradero.", "hecho": "A oscuras, el panel se relaja. «Pase, pase, que no se ve nada»."},
                "a": {"nombre": "Respiradero trasero", "arte": ["grieta", 50, 36], "cuando": ["crouch"], "pone": ["d"],
                    "falta": "Está a la altura de las rodillas. Las tuyas, hoy.", "hecho": "Entras a gatas y mirando al suelo. Es lo más educado que has hecho nunca."},
            },
            "dentro": {"nombre": "El generador", "raza": "maquina", "arte": ["generador", 84, 84],
                "hola": "Brrr… (Te ve. Se para. Se le encienden dos pilotos colorados.)",
                "pregunta": "(Mirando a otro lado) ¿Qué tal todo?", "cuenta": "Brr. Bien. Es que… hago un ruidito. ¿Lo has oído? Todos lo oyen. Un «ñic» al final. Los generadores de verdad no hacen «ñic».",
                "vale": "Yo no he oído nada."},
            "decide": "dentro", "logro": "El generador trabaja sin vergüenza.", "ia": "Hace un ruidito y se esconde. Tú haces cuarenta y vas a los sitios.",
            "fin": [
                {"digo": "Hacer «ñic» tú también, con las cuatro muñecas.", "responde": "¿Ñic? ¿Tú también? …¡Brrrrrr-ÑIC! ¡BRRRR-ÑIC! ¡ÑIC!",
                    "luego": "¡Brrrr-ñic! ¡Mira! ¡Sin manos! ¡Brrrr-ñic!", "otro": "¡Qué luz! ¡Y qué «ñic»! Mi difunto hacía el mismo. Me he puesto a bailar.",
                    "razas": {"jubilado": 4, "mohocrata": 1}},
                {"digo": "Apretarle el tornillo que suena.", "responde": "Brrrr. …Brrrr. Ya no está. Gracias. Creo. Brrrr. Te ha sobrado esto.",
                    "luego": "Brrrr. Todo normal. Como los demás. Brrrr.", "otro": "Va como la seda. Ya no hace «ñic». No sé por qué me ha dado pena.",
                    "razas": {"jubilado": 1}, "pieza": True},
            ],
        },
        {
            "id": "oscuro", "nombre": "El club de la oscuridad", "muro": "seta",
            "plano": """
    #####     
  ###...####  
 ##........## 
##..##.......#
#...##..N....#
#............#
##.......##..#
 ##......##.## 
  ##......##  
   ###DDD#    
     K      G 
  b           
""",
            "da": {"nombre": "Portavoz Umbela (Mohócrata)", "raza": "mohocrata",
                "hola": "Baja esa mirada, que deslumbra.",
                "pregunta": "¿Tenéis un club a oscuras?",
                "cuenta": "Un club de setas que echan de menos la oscuridad. Con tanta bombilla ya no hay donde crecer. No dejan pasar a nadie que brille. En la puerta te preguntan qué ves. Hay que contestar la verdad: «nada».",
                "vale": "Hasta luego. No enciendas nada."},
            "portero": {"nombre": "Sombra de Turno", "raza": "mohocrata",
                "hola": "¿Qué ves?",
                "clave": "Nada.", "responde": "Nada. (Suspira.) Qué gusto. Pasa, y no choques con nadie. Bueno, choca un poco. Es la gracia.",
                "abierto": "¿Sigues sin ver nada? Precioso.", "abre": "D"},
            "cosas": {
                "b": {"nombre": "Interruptor general", "arte": ["panel", 48, 56], "pone": ["D"], "ruido": 1000,
                    "hecho": "Clac. Se apaga medio barrio. En el club abren la puerta para aplaudirte."},
            },
            "dentro": {"nombre": "Micelio Tenue, presidente", "raza": "mohocrata",
                "hola": "Bienvenido. No te vemos. Es lo mejor que podemos decirte.",
                "pregunta": "¿Qué hacéis aquí?", "cuenta": "Nada, y sin que se note. Fuera todo está encendido y todos tienen que tener buena cara. Aquí un señor lloró una hora el otro día. No sabemos quién. Le dimos la mano entre todos. Creo que era un Jubilado.",
                "vale": "No os molesto más."},
            "decide": "dentro", "logro": "El club de la oscuridad tiene futuro.", "ia": "Un sitio donde nadie te ve la cara. Deberían ponerlo en todos los espejos.",
            "fin": [
                {"digo": "Que apaguen la calle una hora cada noche. Para todos.", "responde": "¿Una hora de noche de verdad? ¿Con los de las bombillas también? …¡Se aprueba! No sé quién ha votado, no se ve.",
                    "luego": "Anoche vino una Jubilada. Dijo que se veían estrellas. No sabíamos que había.", "otro": "Una hora de oscuridad oficial. Hemos crecido dos centímetros. De la emoción.",
                    "razas": {"mohocrata": 4, "jubilado": 2}},
                {"digo": "Vender linternas en la puerta.", "responde": "¿Linternas? ¿Aquí? …¿A cuánto? Es horrible. Es buenísimo. Toma, un adelanto.",
                    "luego": "Ya nos vemos las caras. Resulta que nos caíamos mejor antes.", "otro": "Ahora el club es «de penumbra con tarifa». Me he dado de baja. Con luz.",
                    "razas": {"mohocrata": -3, "jubilado": 1}, "pieza": True},
            ],
        },
    ],
}
