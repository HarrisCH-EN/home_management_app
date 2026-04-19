import 'package:hive_flutter/hive_flutter.dart';

enum TransactionType { stockIn, stockOut }

enum TransactionSource { manual, batchImport, shoppingReceived, quickConsume }

class ItemTransaction {
  final String txId;
  final String itemId;
  final TransactionType type;
  final int quantity;
  final DateTime timestamp;
  final String operatorId;
  final String? note;
  final TransactionSource source;

  const ItemTransaction({
    required this.txId,
    required this.itemId,
    required this.type,
    required this.quantity,
    required this.timestamp,
    required this.operatorId,
    this.note,
    this.source = TransactionSource.manual,
  });
}

class ItemTransactionAdapter extends TypeAdapter<ItemTransaction> {
  @override
  final int typeId = 2;

  @override
  ItemTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final index = reader.readByte();
      final value = reader.read();
      fields[index] = value;
    }
    return ItemTransaction(
      txId: fields[0] as String,
      itemId: fields[1] as String,
      type: TransactionType.values[fields[2] as int],
      quantity: fields[3] as int,
      timestamp: fields[4] as DateTime,
      operatorId: fields[5] as String? ?? '',
      note: fields[6] as String?,
      source: fields.containsKey(7) && fields[7] is int
          ? TransactionSource.values[fields[7] as int]
          : TransactionSource.manual,
    );
  }

  @override
  void write(BinaryWriter writer, ItemTransaction obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.txId)
      ..writeByte(1)
      ..write(obj.itemId)
      ..writeByte(2)
      ..write(obj.type.index)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.operatorId)
      ..writeByte(6)
      ..write(obj.note)
      ..writeByte(7)
      ..write(obj.source.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) &&
      other is ItemTransactionAdapter &&
      other.runtimeType == runtimeType &&
      other.typeId == typeId;
}
