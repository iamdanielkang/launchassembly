module ComboboxHelper
  # Renders a dark-themed Stimulus combobox to replace native <select>.
  #
  #   combobox_field name:        "opportunity[company_id]",
  #                  options:     Company.ordered.map { |c| { value: c.id, label: c.name } },
  #                  selected:    @opportunity.company_id,
  #                  placeholder: "— No company —",
  #                  creatable:   { name: "opportunity[new_company_name]", label: "Create" },
  #                  actions:     [{ label: "Generate company name from contact", event: "generate-company" }]
  def combobox_field(name:, options:, selected: nil, placeholder: "Select…",
                     searchable: true, creatable: nil, blank: true, actions: [],
                     controller_data: {}, classes: nil)
    options_array  = options.map { |o| { value: o[:value].to_s, label: o[:label].to_s } }
    selected_str   = selected.to_s
    selected_label = options_array.find { |o| o[:value] == selected_str }&.dig(:label)

    data = {
      controller:                 "combobox",
      combobox_options_value:     options_array.to_json,
      combobox_selected_value:    selected_str,
      combobox_name_value:        name,
      combobox_placeholder_value: placeholder,
      combobox_searchable_value:  searchable.to_s,
      combobox_blank_value:       blank.to_s
    }
    if creatable
      data[:combobox_creatable_value]    = "true"
      data[:combobox_create_name_value]  = creatable[:name]
      data[:combobox_create_label_value] = creatable[:label] || "Create"
    end
    data[:combobox_actions_value] = actions.to_json if actions.any?
    data.merge!(controller_data)

    container_classes = ["relative", classes].compact.join(" ")

    content_tag(:div, class: container_classes, data: data) do
      parts = []
      parts << hidden_field_tag(name, selected_str, data: { combobox_target: "hidden" })
      parts << hidden_field_tag(creatable[:name], "", data: { combobox_target: "createName" }) if creatable
      parts << combobox_button(selected_label, placeholder)
      parts << combobox_panel(searchable, actions)
      safe_join(parts)
    end
  end

  def combobox_button(selected_label, placeholder)
    label_classes = selected_label.present? ? "text-cream truncate" : "text-slate-500 truncate"
    label_html = content_tag(:span, selected_label.presence || placeholder,
                             class: label_classes,
                             data: { combobox_target: "buttonLabel" })
    chevron = '<svg class="w-4 h-4 text-slate-400 shrink-0" viewBox="0 0 20 20" fill="currentColor"><path fill-rule="evenodd" clip-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.06l3.71-3.83a.75.75 0 111.08 1.04l-4.25 4.39a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z"/></svg>'.html_safe

    content_tag(:button,
                safe_join([label_html, chevron]),
                type: "button",
                class: "w-full bg-slate-800 border border-slate-700 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/50 focus:border-amber-500 transition-colors flex items-center justify-between gap-2 cursor-pointer",
                data: { combobox_target: "button", action: "click->combobox#toggle" })
  end

  def combobox_panel(searchable, actions)
    content_tag(:div, hidden: true,
                class: "absolute z-30 mt-1 w-full bg-slate-900 border border-slate-700 rounded-lg shadow-xl overflow-hidden",
                data: { combobox_target: "panel" }) do
      parts = []

      if searchable
        parts << content_tag(:div, class: "p-2 border-b border-slate-800") do
          tag.input(type: "text",
                    placeholder: "Search…",
                    class: "w-full bg-slate-950 border border-slate-800 rounded-md px-2 py-1.5 text-cream text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/40 focus:border-amber-500",
                    data: { combobox_target: "search", action: "input->combobox#filter keydown->combobox#keydown" })
        end
      end

      parts << content_tag(:div, "", class: "max-h-64 overflow-y-auto py-1", data: { combobox_target: "list" })

      if actions.any?
        parts << content_tag(:div, class: "border-t border-slate-800 p-1", data: { combobox_target: "actions" }) do
          safe_join(actions.map do |a|
            button_tag(a[:label], type: "button",
                       class: "w-full text-left px-3 py-2 text-sm text-amber-400 hover:bg-slate-800/70 hover:text-amber-300 rounded transition-colors cursor-pointer",
                       data: { event: a[:event], action: "click->combobox#runAction" })
          end)
        end
      end

      safe_join(parts)
    end
  end
end
