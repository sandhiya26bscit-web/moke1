import '../models/property_comparison.dart';

abstract final class PropertyComparisonData {
  static List<RentalPropertyOption> sampleProperties() {
    return const [
      RentalPropertyOption(
        id: 'prop_green_meadow',
        name: 'Green Meadow 4B',
        locality: 'Indiranagar, 12th Main',
        distanceToTransit: '450 m to Metro',
        configuration: '2 BHK • Semi-Furnished',
        monthlyRent: 24000,
        securityDeposit: 120000,
        maintenanceFee: 2500,
        estimatedUtilities: 3200,
        facilities: [
          'Covered Parking',
          'Power Backup',
          '24x7 Security',
          'Lift',
          'Balcony',
        ],
        isSelected: true,
      ),
      RentalPropertyOption(
        id: 'prop_oakridge',
        name: 'Oakridge Villa 12',
        locality: 'Koramangala, 4th Block',
        distanceToTransit: '900 m to Bus Hub',
        configuration: '2 BHK • Fully Furnished',
        monthlyRent: 27500,
        securityDeposit: 100000,
        maintenanceFee: 3000,
        estimatedUtilities: 3500,
        facilities: [
          'Covered Parking',
          'Gym',
          'Power Backup',
          '24x7 Security',
          'Lift',
          'Clubhouse',
        ],
        isSelected: true,
      ),
      RentalPropertyOption(
        id: 'prop_silver_oak',
        name: 'Silver Oak 2A',
        locality: 'HSR Layout, Sector 2',
        distanceToTransit: '600 m to Ring Road',
        configuration: '1 BHK • Semi-Furnished',
        monthlyRent: 18500,
        securityDeposit: 75000,
        maintenanceFee: 1500,
        estimatedUtilities: 2400,
        facilities: [
          'Two-Wheeler Parking',
          'Power Backup',
          'CCTV',
        ],
        isSelected: false,
      ),
    ];
  }
}
