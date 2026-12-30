import '../models/house_inspection.dart';

abstract final class HouseInspectionData {
  static HouseInspectionReport sampleReport() {
    final date = DateTime(2026, 12, 30);

    return HouseInspectionReport(
      id: 'insp_green_meadow_4b',
      propertyName: 'Green Meadow Apartment 4B',
      inspectorName: 'Arjun Nair & Landlord Representative',
      inspectionDate: date,
      overallNotes:
          'Joint move-in inspection completed. Utilities and main door locks verified. Minor paint touch-up and tap washer replacement noted.',
      rooms: [
        RoomInspection(
          id: 'room_living',
          roomName: 'Living Room',
          condition: ConditionRating.good,
          furniture: const [
            FurnitureItem(
              id: 'furn_sofa',
              name: '3-Seater Fabric Sofa',
              status: ConditionRating.good,
              note: 'Clean upholstery, no tears',
            ),
            FurnitureItem(
              id: 'furn_coffee_table',
              name: 'Wooden Coffee Table',
              status: ConditionRating.fair,
              note: 'Light surface marks on corner',
            ),
            FurnitureItem(
              id: 'furn_fan_living',
              name: 'Ceiling Fan & LED Fixture',
              status: ConditionRating.good,
            ),
          ],
          damages: [
            ExistingDamage(
              id: 'dmg_living_wall',
              description: 'Minor scuff mark near balcony sliding door frame',
              severity: DamageSeverity.low,
              recordedAt: date,
            ),
          ],
          notes:
              'Flooring is polished and windows latch smoothly. Balcony mesh door works properly.',
          photos: [
            PhotoRecord(
              id: 'photo_living_1',
              caption: 'Living room wide view',
              fileRef: 'IMG_20261230_living_01.jpg',
              tag: PhotoTag.roomOverview,
              capturedAt: date,
            ),
            PhotoRecord(
              id: 'photo_living_2',
              caption: 'Balcony frame scuff mark',
              fileRef: 'IMG_20261230_living_dmg.jpg',
              tag: PhotoTag.damage,
              capturedAt: date,
            ),
          ],
        ),
        RoomInspection(
          id: 'room_bedroom',
          roomName: 'Master Bedroom',
          condition: ConditionRating.good,
          furniture: const [
            FurnitureItem(
              id: 'furn_bed',
              name: 'Queen Bed Frame & Mattress',
              status: ConditionRating.good,
              note: 'Mattress protector installed',
            ),
            FurnitureItem(
              id: 'furn_wardrobe',
              name: '3-Door Sliding Wardrobe',
              status: ConditionRating.good,
              note: 'All keys handed over',
            ),
          ],
          damages: const [],
          notes:
              'Split AC cools properly and remote control is functional. Curtains freshly cleaned.',
          photos: [
            PhotoRecord(
              id: 'photo_bed_1',
              caption: 'Master bedroom & wardrobe',
              fileRef: 'IMG_20261230_bed_01.jpg',
              tag: PhotoTag.furniture,
              capturedAt: date,
            ),
          ],
        ),
        RoomInspection(
          id: 'room_kitchen',
          roomName: 'Kitchen',
          condition: ConditionRating.fair,
          furniture: const [
            FurnitureItem(
              id: 'furn_chimney',
              name: 'Electric Chimney Hood',
              status: ConditionRating.good,
            ),
            FurnitureItem(
              id: 'furn_cabinets',
              name: 'Modular Overhead Cabinets',
              status: ConditionRating.fair,
              note: 'One hinge slightly loose on top shelf',
            ),
          ],
          damages: [
            ExistingDamage(
              id: 'dmg_kitchen_tile',
              description: 'Small chip on backsplash tile behind sink',
              severity: DamageSeverity.moderate,
              recordedAt: date,
            ),
          ],
          notes:
              'Gas pipeline valve intact and pressure tested. Sink drain flows without blockage.',
          photos: [
            PhotoRecord(
              id: 'photo_kitchen_1',
              caption: 'Kitchen sink backsplash chip',
              fileRef: 'IMG_20261230_kitchen_dmg.jpg',
              tag: PhotoTag.damage,
              capturedAt: date,
            ),
          ],
        ),
        RoomInspection(
          id: 'room_bathroom',
          roomName: 'Bathroom',
          condition: ConditionRating.needsRepair,
          furniture: const [
            FurnitureItem(
              id: 'furn_geyser',
              name: '15L Storage Water Heater',
              status: ConditionRating.good,
            ),
            FurnitureItem(
              id: 'furn_mirror',
              name: 'Mirror Cabinet',
              status: ConditionRating.good,
            ),
          ],
          damages: [
            ExistingDamage(
              id: 'dmg_bath_tap',
              description: 'Slow drip from washbasin cold water tap washer',
              severity: DamageSeverity.high,
              recordedAt: date,
            ),
          ],
          notes:
              'Landlord agreed to replace the tap washer within 7 days of move-in. Exhaust fan operational.',
          photos: [
            PhotoRecord(
              id: 'photo_bath_1',
              caption: 'Washbasin tap drip record',
              fileRef: 'IMG_20261230_bath_tap.jpg',
              tag: PhotoTag.damage,
              capturedAt: date,
            ),
          ],
        ),
      ],
    );
  }
}
