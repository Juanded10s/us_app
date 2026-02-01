// ESTE ARCHIVO SOLO CONTIENE DATOS ESTÁTICOS (TEXTOS)
// NO DEBE TENER FIREBASE NI LÓGICA.

class MissionData {
  static final List<Map<String, dynamic>> dailyMissions = [
    {
      'id': 'daily_1',
      'title': 'Outfit Check 👗👔',
      'description': 'Sube una foto de tu ropa de hoy.',
      'points': 10,
    },
    {
      'id': 'daily_2',
      'title': 'Desayuno de Campeones 🍳',
      'description': '¿Qué estás comiendo? Comparte tu energía.',
      'points': 10,
    },
    {
      'id': 'daily_3',
      'title': 'Cielo del Día ☁️',
      'description': 'Una foto del cielo desde donde estás.',
      'points': 10,
    },
    {
      'id': 'daily_4',
      'title': 'Selfie Tonta 🤪',
      'description': 'Haz una mueca para hacer reír a tu amor.',
      'points': 15,
    },
    {
      'id': 'daily_5',
      'title': 'Algo Azul 💙',
      'description': 'Encuentra algo de color azul y tómale foto.',
      'points': 10,
    },
  ];

  static final List<Map<String, dynamic>> weeklyMissions = [
    {
      'id': 'weekly_1',
      'title': 'Cita Virtual (o Real) 🥂',
      'description': 'Tómense un tiempo para cenar o brindar juntos.',
      'points': 50,
    },
    {
      'id': 'weekly_2',
      'title': 'Noche de Película 🍿',
      'description': 'Vean una película al mismo tiempo (o juntos).',
      'points': 40,
    },
    {
      'id': 'weekly_3',
      'title': 'Detalle Sorpresa 🎁',
      'description': 'Compra o haz algo pequeño para el otro.',
      'points': 60,
    },
  ];

  static final List<Map<String, dynamic>> specialMissions = [
    {
      'id': 'special_1',
      'title': 'Primer Viaje Juntos ✈️',
      'description': 'Foto en el aeropuerto o terminal.',
      'points': 200,
    },
    {
      'id': 'special_2',
      'title': 'Aniversario 🎉',
      'description': 'Foto celebrando un año más.',
      'points': 500,
    },
    {
      'id': 'special_3',
      'title': 'Conociendo a la Familia 👨‍👩‍👧‍👦',
      'description': 'Foto grupal con la familia del otro.',
      'points': 300,
    },
  ];
}
