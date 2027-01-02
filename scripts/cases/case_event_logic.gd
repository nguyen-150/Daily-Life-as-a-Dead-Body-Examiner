class_name CaseEventLogic
extends RefCounted
## Per-case event logic. The default behaviour plays the manager lines configured in
## CaseData.radio_lines. Later cases subclass this and override the hooks for special events.
##
## Radio line keys: "arrival", "task:<task_id>", "available:<task_id>", "closed".


func on_case_arrived(ctx: CaseManager) -> void:
	ctx.say_lines("arrival")


## `newly_available` lists the task ids that became available because of this completion.
func on_task_completed(task_id: StringName, ctx: CaseManager, newly_available: Array) -> void:
	ctx.say_lines("task:%s" % task_id)
	for id in newly_available:
		ctx.say_lines("available:%s" % id)


func on_case_closed(ctx: CaseManager) -> void:
	ctx.say_lines("closed")
