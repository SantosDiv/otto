module ApplicationHelper
	def sidebar_menu_link_class(section)
		base_classes = "block rounded-md px-3 py-2 text-sm font-medium transition-colors"
		active_classes = "bg-[#121526] text-white"
		inactive_classes = "text-[#5B667E] hover:bg-[#121526] hover:text-white"

		active = case section
						 when :dashboard
							 controller_name == "dashboard"
						 when :patients
							 controller_name == "patients"
						 when :appointments
							 controller_name == "google_calendars"
						 else
							 false
						 end

		"#{base_classes} #{active ? active_classes : inactive_classes}"
	end
end
