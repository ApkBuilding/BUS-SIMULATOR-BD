extends Node
class_name PassengerManager

signal passenger_count_changed(count: int)
signal fare_collected(amount: int)

@export var ticket_fare := 50
var passenger_count := 0
var total_fares := 0

func board_passengers(amount: int) -> void:
    var added := maxi(0, amount)
    passenger_count += added
    passenger_count_changed.emit(passenger_count)

func leave_passengers(amount: int) -> void:
    passenger_count = maxi(0, passenger_count - maxi(0, amount))
    passenger_count_changed.emit(passenger_count)

func collect_fares() -> int:
    var amount := passenger_count * ticket_fare
    total_fares += amount
    fare_collected.emit(amount)
    return amount
