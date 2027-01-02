class_name CaseTypes
extends RefCounted
## Shared enums and display helpers for the case management framework.

enum Status { PENDING, UNDER_REVIEW, VERIFICATION_REQUIRED, COMPLETED, EMERGENCY_HOLD }
enum Finding { NONE, ROUTINE, DOCUMENTATION_DISCREPANCY, IDENTITY_MISMATCH, REQUIRES_VERIFICATION, EMERGENCY_ASSISTANCE }
enum Disposition { FAMILY_HANDOVER, CREMATION, TEMPORARY_STORAGE, DELAYED_TRANSFER, SPECIAL_INSTRUCTIONS }


static func status_text(status: int) -> String:
	match status:
		Status.PENDING:
			return "Pending"
		Status.UNDER_REVIEW:
			return "Under Review"
		Status.VERIFICATION_REQUIRED:
			return "Verification Required"
		Status.COMPLETED:
			return "Completed"
		Status.EMERGENCY_HOLD:
			return "Emergency Hold"
	return "Unknown"


## Colour that reads on a light (paper or old software) background. Lighten it for dark backgrounds.
static func status_color(status: int) -> Color:
	match status:
		Status.PENDING:
			return Color(0.45, 0.4, 0.1)
		Status.UNDER_REVIEW:
			return Color(0.1, 0.3, 0.6)
		Status.VERIFICATION_REQUIRED:
			return Color(0.65, 0.35, 0.05)
		Status.COMPLETED:
			return Color(0.1, 0.45, 0.15)
		Status.EMERGENCY_HOLD:
			return Color(0.7, 0.1, 0.1)
	return Color.BLACK


static func finding_text(finding: int) -> String:
	match finding:
		Finding.ROUTINE:
			return "Routine"
		Finding.DOCUMENTATION_DISCREPANCY:
			return "Documentation discrepancy"
		Finding.IDENTITY_MISMATCH:
			return "Identity mismatch"
		Finding.REQUIRES_VERIFICATION:
			return "Requires further verification"
		Finding.EMERGENCY_ASSISTANCE:
			return "Emergency assistance required"
	return "Not recorded"


static func disposition_text(disposition: int) -> String:
	match disposition:
		Disposition.FAMILY_HANDOVER:
			return "Family Handover"
		Disposition.CREMATION:
			return "Cremation"
		Disposition.TEMPORARY_STORAGE:
			return "Temporary Storage"
		Disposition.DELAYED_TRANSFER:
			return "Delayed Transfer"
		Disposition.SPECIAL_INSTRUCTIONS:
			return "Special Instructions"
	return "Unknown"
