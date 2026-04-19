import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_management_app/data/models/item.dart';

class ItemAdapter extends TypeAdapter<Item> {
  @override
  final int typeId = 0;

  @override
  Item read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final index = reader.readByte();
      final value = reader.read();
      fields[index] = value;
    }
    return Item(
      itemId: fields[0] as String,
      familyId: fields[1] as String,
      name: fields[2] as String,
      brand: fields[3] as String? ?? '',
      category: fields[4] as String,
      quantity: fields[5] as int,
      maxQuantity: fields[6] as int,
      unit: fields[7] as String? ?? '',
      location: fields[8] as String,
      produceDate: fields[9] as DateTime?,
      expireDate: fields[10] as DateTime?,
      lowStockThreshold: fields[11] as int? ?? 1,
      status: fields[12] as String? ?? 'unopened',
      addedBy: fields[13] as String,
      ownerId: fields[14] as String? ?? 'family',
      imageUrl: fields[15] as String?,
      notes: fields[16] as String?,
      price: fields.length > 19 ? fields[19] as double? : null,
      barcode: fields.containsKey(20) ? fields[20] as String? : null,
      createdAt: fields[17] as DateTime,
      updatedAt: fields[18] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Item obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.itemId)
      ..writeByte(1)
      ..write(obj.familyId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.brand)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.quantity)
      ..writeByte(6)
      ..write(obj.maxQuantity)
      ..writeByte(7)
      ..write(obj.unit)
      ..writeByte(8)
      ..write(obj.location)
      ..writeByte(9)
      ..write(obj.produceDate)
      ..writeByte(10)
      ..write(obj.expireDate)
      ..writeByte(11)
      ..write(obj.lowStockThreshold)
      ..writeByte(12)
      ..write(obj.status)
      ..writeByte(13)
      ..write(obj.addedBy)
      ..writeByte(14)
      ..write(obj.ownerId)
      ..writeByte(15)
      ..write(obj.imageUrl)
      ..writeByte(16)
      ..write(obj.notes)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.updatedAt)
      ..writeByte(19)
      ..write(obj.price)
      ..writeByte(20)
      ..write(obj.barcode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) &&
      other is ItemAdapter &&
      other.runtimeType == runtimeType &&
      other.typeId == typeId;
}
