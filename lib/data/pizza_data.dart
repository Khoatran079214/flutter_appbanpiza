import '../models/pizza.dart';

final List<Pizza> samplePizzas = [
  const Pizza(
    id: 'P1',
    name: 'Margherita',
    description:
        'Pizza truyền thống với sốt cà chua, phô mai mozzarella và lá húng quế.',
    price: 7.50,
    image: 'assets/images/pizza1.png',
    rating: 4.6,
  ),
  const Pizza(
    id: 'P2',
    name: 'Pepperoni',
    description:
        'Pizza pepperoni đậm đà với phô mai béo ngậy – món được yêu thích.',
    price: 9.00,
    image: 'assets/images/pizza2.png',
    rating: 4.8,
  ),
  const Pizza(
    id: 'P3',
    name: 'BBQ Gà',
    description: 'Pizza sốt BBQ với thịt gà, hành tây và phô mai mozzarella.',
    price: 10.50,
    image: 'assets/images/pizza3.png',
    rating: 4.5,
  ),
];
