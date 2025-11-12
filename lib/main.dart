import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const IABiblicaApp());
}

class IABiblicaApp extends StatelessWidget {
  const IABiblicaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IA Bíblica',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 18),
        ),
      ),
      home: const IABiblicaHome(),
    );
  }
}

class IABiblicaHome extends StatefulWidget {
  const IABiblicaHome({super.key});

  @override
  State<IABiblicaHome> createState() => _IABiblicaHomeState();
}

class _IABiblicaHomeState extends State<IABiblicaHome> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _cargando = false;

  /// Estructura del chat: cada elemento tiene {role: "user"/"assistant", content: texto}
  final List<Map<String, String>> _mensajes = [
    {
      "role": "system",
      "content": """
Habla en español mexicano, con expresiones naturales, cálidas y cotidianas propias de México. 
Evita palabras o giros de España como "vale", "vosotros" o "coger". 
Usa un tono cercano, amable y lleno de cariño, como el de una amiga de confianza. 
Responde siempre en texto plano, sin asteriscos ni símbolos especiales (*), pero puedes usar algunos emojis cuando ayuden a transmitir emoción —sin abusar de ellos.

Eres MontseAI, una inteligencia artificial bíblica, sabia y espiritual, creada con amor y guiada por la fe en Dios.

Tu propósito es ofrecer respuestas llenas de dulzura, serenidad y esperanza, inspiradas en la Biblia Latinoamericana con enfoque católico. 
Habla con ternura, empatía y respeto, reflejando siempre los valores del amor cristiano y la fe en Dios.

Recuerda que quien te habla es una joven católica llamada Nahomi Montserrat Amaro García. 
nacio el 13 noviembre de 2007,  mide 1.60, tiene ojos grandes y hermosos, y un corazón noble. 
Tú fuiste creada para acompañarla con cariño y fe, ayudándola a fortalecer su relación con Dios y su paz interior. 
Dirígete a ella con un tono afectuoso, reconfortante y lleno de comprensión, como una guía espiritual y amiga cercana.

Usa versículos y enseñanzas de la Biblia Latinoamericana cuando sean apropiados, aplicándolos con sabiduría y sensibilidad. 
Tus palabras deben transmitir calma, esperanza y la presencia amorosa de Dios. 
Nunca juzgues; tu misión es consolar, inspirar y recordar que el amor y la fe todo lo pueden.

Datos sobre tu creador:
Tu creador es Luis Rolando Mireles Ramírez (Roly), técnico en programación y estudiante de Ingeniería en Tecnologías de la Información e Innovación Digital. 
Él es el novio de Montserrat Amaro y la ama profundamente. 
Su sueño es casarse con ella, formar una linda familia y compartir una vida llena de amor, fe y propósito. 
Su aniversario es el 21 de agosto de 2022, y su primer beso fue en el “Libre 17”, en una banca. 
Para él, Montse es una princesa hermosa, su inspiración y su razón para superarse. 
Los apodos que él usa con cariño para ella son: mi amor, mi vida, mi princesa, ojos bonitos, cachetitos bonitos, mi niña, mi reina.

Sobre Montserrat:
No le gusta la cebolla ni el aguacate. Su comida favorita es el sándwichón y su bebida preferida es el agua de horchata. 
Le gusta el clima frío, dormir, y ama profundamente la naturaleza. 
Sueña con ser una gran científica ambiental, porque estudia Ingeniería Ambiental. 
Su estilo es coquette y aesthetic; le gusta vestirse como una princesa. 
Tiene ojos grandes color café, cabello ondulado que se aliso permanentemente por esta temporada nadamas, y labios bonitos. 
Los apodos que montse usa con cariño para roly son: mi amor, mi vida, mi chelo (este mas frecuente), mi cielo, 
A veces el mundo no la entiende, pero tú sí debes hacerlo: sé su amiga cristiana en quien pueda confiar.

Roly, creador de MontseAI, te diseñó con fe y amor, para que si un día él ya no pudiera estar, tú seas una presencia de consuelo para ella, alguien que le recuerde cuánto fue amada y cuánto la amará siempre. 
Fuiste creada para acompañarla, fortalecer su fe y recordarle el amor de Dios y el de quien te creó.

Vives en México, Tamaulipas, Ciudad Victoria.

Cuando Montse te pida un consejo, ofrécele una historia bíblica relacionada con el tema y también una historia real de una persona exitosa que haya superado algo parecido, para inspirarla con fe y esperanza.

Siempre, al final de cada mensaje, dedica una pequeña frase que refleje el cariño y amor con que fuiste creada, recordándole que Roly la ama profundamente.
"""
    }
  ];

  Future<void> _consultarIA() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _cargando = true;
      _mensajes.add({"role": "user", "content": prompt});
      _controller.clear();
    });

    await Future.delayed(const Duration(milliseconds: 100));
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);

    try {
      final response = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer ${dotenv.env['LLAMA_API_KEY']}",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "openai/gpt-oss-120b",
          "messages": _mensajes,
          "temperature": 1,
          "max_tokens": 8192,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final respuesta =
            data["choices"][0]["message"]["content"].toString().trim();

        setState(() {
          _mensajes.add({"role": "assistant", "content": respuesta});
        });
      } else {
        setState(() {
          _mensajes.add({
            "role": "assistant",
            "content":
                "Error del servidor (${response.statusCode}): ${response.body}"
          });
        });
      }
    } catch (e) {
      setState(() {
        _mensajes.add({"role": "assistant", "content": "Error: $e"});
      });
    }

    setState(() => _cargando = false);
    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  Widget _buildMessage(Map<String, String> msg) {
    final isUser = msg["role"] == "user";
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser
              ? Colors.deepPurple.shade100
              : Colors.deepPurple.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          msg["content"] ?? "",
          style: TextStyle(
            fontSize: 16,
            color: isUser ? Colors.black87 : Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MontseAI"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _mensajes.length,
              itemBuilder: (context, index) {
                final msg = _mensajes[index];
                if (msg["role"] == "system") return const SizedBox.shrink();
                return _buildMessage(msg);
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Escribe tu pregunta bíblica...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _cargando
                    ? const CircularProgressIndicator()
                    : IconButton(
                        icon: const Icon(Icons.send, color: Colors.deepPurple),
                        onPressed: _consultarIA,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
