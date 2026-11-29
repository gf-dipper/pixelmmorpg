class_name DamageInfo
extends RefCounted
## One hit: how much, from whom, which way. Created by a Hitbox (or a test) and handed to a Hurtbox.
## Pure data, no scene dependency.

var amount: int = 0
## The attacking entity (Player, Enemy, Boss or a projectile owner). May be null (environment, tests).
var source: Object = null
## Creature / attack id for logs and HUD ("player", "sporeling_headbutt", ...).
var source_id: String = ""
## Push direction (unit vector, from the attacker towards the victim). ZERO = no push.
var direction: Vector2 = Vector2.ZERO
## Knockback distance in px (the victim decides how fast it travels).
var knockback: float = 0.0


static func create(amount_value: int, source_object: Object = null, id: String = "",
		push_direction: Vector2 = Vector2.ZERO, knockback_px: float = 0.0) -> DamageInfo:
	var info: DamageInfo = DamageInfo.new()
	info.amount = maxi(amount_value, 0)
	info.source = source_object
	info.source_id = id
	info.direction = push_direction.normalized() if push_direction != Vector2.ZERO else Vector2.ZERO
	info.knockback = maxf(knockback_px, 0.0)
	return info


func duplicate_info() -> DamageInfo:
	return DamageInfo.create(amount, source, source_id, direction, knockback)
