module LoanProApiClient
  def self.request(context, method:, endpoint:, payload: nil, params: nil)
    url = params ? "#{endpoint}?#{URI.encode_www_form(params)}" : endpoint

    case method.to_s.downcase
    when "get" then context.send(:get, url)
    when "post" then context.send(:post, url, payload)
    when "put" then context.send(:put, url, payload)
    else
      raise "Unsupported method: #{method}"
    end
  rescue => e
    context.send(:error, "#{method.upcase} #{url} failed: #{e.message}")
  end
end

module SimpleFields
  def self.string(name:, label:, **options)
    default_options("string")
      .merge(options)
      .merge(name: name, label: label)
  end

  def self.integer(name:, label:, **options)
    default_options("integer")
      .merge(options)
      .merge(name: name, label: label, control_type: "integer")
  end

  def self.text_area(name:, label:, **options)
    default_options("string")
      .merge(options)
      .merge(name: name, label: label, control_type: "text_area")
  end

  def self.object(name:, label:, properties:, **options)
    {
      name: name,
      label: label,
      type: "object",
      properties: properties,
      sticky: true,
      optional: false
    }.merge(options)
  end

  def self.default_options(type)
    {type: type, control_type: "text", sticky: true, optional: false}
  end
end

# frozen_string_literal: true

module RdnFields
  def self.common_fields
    [
      SimpleFields.integer(name: "loan_id", label: "Loan ID"),
      SimpleFields.string(name: "rdn_case_number", label: "RDN Case Number"),
      SimpleFields.integer(name: "rdn_case_number_custom_field_id", label: "RDN Case Number Custom Field ID"),
      SimpleFields.integer(name: "previous_rdn_case_number_custom_field_id",
        label: "Previous RDN Case Number Custom Field ID"),
      SimpleFields.integer(name: "rdn_last_updated_custom_field_id", label: "RDN Last Updated Custom Field ID"),
      SimpleFields.string(name: "rdn_last_updated_value", label: "RDN Last Updated Value"),
      SimpleFields.object(
        name: "note_section",
        label: "Note Parameters",
        properties: [
          SimpleFields.integer(name: "category_id", label: "Category Id"),
          SimpleFields.string(name: "subject", label: "Subject"),
          SimpleFields.text_area(name: "body", label: "Body"),
          SimpleFields.string(name: "failure_subject", label: "Failure Subject")
        ]
      )
    ]
  end
  # In RdnFields (e.g. near the top of the module, after common_fields or event_type_fields)

  def self.event_type_fields(event_type)
    fields = case event_type
    when "101"
      [
        SimpleFields.integer(
          name: "custom_field_id_repossesion_type",
          label: "Custom Field Id Repossesion Type"
        )
      ]
    when "300"
      [
        SimpleFields.integer(
          name: "custom_field_id_repossesion_address",
          label: "Custom Field Id Repossesion Address"
        ),
        SimpleFields.integer(
          name: "custom_field_id_repossesion_company",
          label: "Custom Field Id Repossesion Company"
        )
      ]
    when "301"
      [
        SimpleFields.integer(
          name: "loan_status_id",
          label: "Loan Status Id"
        ),
        SimpleFields.integer(
          name: "loan_sub_status_id",
          label: "Loan Sub Status Id"
        ),
        SimpleFields.integer(
          name: "portfolio_ids",
          label: "Portfolio IDs"
        )
      ]
    when "600"
      [
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_vendor_assigned_name",
          label: "Custom Field Id RDN Case Vendor Assigned Name"
        ),
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_vendor_assigned_phone",
          label: "Custom Field Id RDN Case Vendor Assigned Phone"
        ),
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_order_date",
          label: "Custom Field Id RDN Case Order Date"
        )
      ]
    when "602"
      [
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_closed_reason",
          label: "Custom Field Id RDN Case Closed Reason"
        ),
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_closed_date",
          label: "Custom Field Id RDN Case Closed Date"
        )
      ]
    when "603"
      [
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_hold_date",
          label: "Custom Field Id RDN Case Hold Date"
        )
      ]
    when "604"
      [
        SimpleFields.integer(
          name: "custom_field_id_rdn_case_closed_reason",
          label: "Custom Field Id RDN Case Closed Reason"
        ),
        SimpleFields.string(
          name: "close_reason",
          label: "Close Reason"
        )
      ]
    end

    fields || []
  end
end

module RdnActions
  def self.event_types
    {
      title: "RDN Event Type",
      subtitle: "RDN implementation",

      config_fields: [
        {
          name: "event_type",
          label: "Event Type",
          control_type: "select",
          pick_list: "rdn_event_types",
          optional: false
        }
      ],

      input_fields: lambda do |_object_definitions, _connection, config_fields|
        note_fields = RdnFields.common_fields
        event_type_fields = RdnFields.event_type_fields(config_fields["event_type"])

        event_type_fields + note_fields
      end,

      execute: lambda do |_connection, input|
        # LoanProApiClient.request(
        #  self,
        #  method: :put,
        #  endpoint: "odata.svc/Loans(#{input['loan_id']})",
        #  payload: payload
        # )

        params = {"$select": "id,settingsId"}

        LoanProApiClient.request(
          self,
          method: :get,
          endpoint: "odata.svc/Loans(#{input["loan_id"]})?$select=id,settingsId",
          payload: params
        )

        # settings_id = lp_client.fetch_loan(
        #    loan_id,
        #    params={"$select": "id,settingsId"},
        # )["settingsId"]
      end,

      output_fields: lambda do |_object_definitions, _connection, _config_fields|
        [
          {name: "categoryId", label: "Category Id", type: "integer", optional: false, sticky: true,
           control_type: "integer"},
          {name: "subject", label: "Subject", type: "string", optional: false, sticky: true},
          {name: "body", label: "Body", type: "string", optional: false, sticky: true, control_type: "text_area"},
          {name: "payload", label: "Payload JSON", type: "string", optional: true, control_type: "text_area"}
        ]
      end
    }
  end

  # this is to get base loan information to be used in other actions.
  def self.base_action
    {
      title: "Get Loan Information",
      subtitle: "Using RDN Case ID Get Loan Information",

      config_fields: [
        {
          name: "rdn_case_number",
          label: "RDN Case ID",
          control_type: "string",
          optional: false,
          details: {
            real_name: "rdn_case_number"
          }
        },
        {
          name: "rdn_case_number_custom_field_id",
          label: "Case ID - Custom Field ID",
          control_type: "integer",
          optional: false,
          details: {
            real_name: "rdn_case_number_cf_id"
          }
        },
        {
          name: "previous_rdn_case_number_custom_field_id",
          label: "Previous Case ID - Custom Field ID",
          control_type: "integer",
          optional: false,
          details: {
            real_name: "rdn_previous_case_number_cf_id"
          }
        },
        {
          name: "rdn_last_updated_custom_field_id",
          label: "Last Updated - Custom Field ID",
          control_type: "integer",
          optional: false,
          details: {
            real_name: "rdn_last_updated_cf_id"
          }
        },
        {
          name: "rdn_last_updated_value",
          label: "Last Updated Value",
          control_type: "string",
          optional: false,
          details: {
            real_name: "rdn_last_updated_cf_id"
          }
        }
      ],

      # execute: lambda do |_connection, input|

      #   filter_stmt = f"customFieldId eq {input['rdn_case_number_custom_field_id']} and customFieldValue eq '{input['rdn_case_number']}' and entityType eq 'Entity.LoanSettings'"
      #   params = { "$filter": filter_stmt }
      #   LoanProApiClient.request(
      #     self,
      #     method: :get,
      #     endpoint: "odata.svc/Loans(#{input['loan_id']})?$select=id,settingsId",
      #   )
      # end,

      execute: lambda do |_connection, input|
        call(:get_base_loan_information, self, input, _connection)
      end,

      output_fields: lambda do |_object_definitions, _connection, _input_fields|
        [
          {name: "loan_id", label: "Loan Id", type: "integer", optional: false, sticky: true,
           control_type: "integer"},
          {name: "loan_settings_id", label: "Loan Settings Id", type: "string", optional: false, sticky: true,
           control_type: "integer"},
          {name: "previous_rdn_case_number", label: "Previous RDN Case Number", type: "string", optional: false,
           sticky: true, control_type: "string"},
          {name: "rdn_last_updated", label: "Last Updated", type: "string", optional: false, sticky: true,
           control_type: "string"}
        ]
      end

    }
  end
end

module RdnTriggers
  def self.updated_case
    {
      title: "New Event / Update",

      subtitle: "Triggers when a new event is found in RDN.",

      description: lambda do |input, picklist_label|
        "New update or event on a <span class='provider'>case</span> " \
        "in <span class='provider'>RDN</span>"
      end,

      help: "Creates a job when a new event or update is made on a case in " \
      "RDN. Each new event creates a separate job.",

      input_fields: lambda do |_object_definitions|
        [
          {
            name: "monitored_event_types",
            label: "Monitored Event Types",
            control_type: "multiselect",
            pick_list: "rdn_event_types",
            optional: false
          },
          {
            name: "last_event_id",
            label: "Last Event ID",
            type: "string",
            optional: false,
            sticky: true,
            hint: "When you start this recipe for the first time, it picks up " \
                  "trigger events with IDs greater than your listed ID. This " \
                  "is a required field."
          }
        ]
      end,

      poll: lambda do |_connection, input, closure, eis, eos|
        # workato has a limit of 100 events per poll, so we limit so the recipe doesn't stop unexpectedly.
        max_events = 1000

        closure = {} unless closure.present?

        # mainly used for the first poll, so that the recipe continues.
        last_id = (closure["cursor"] || input["last_event_id"]).to_i

        # the api call to rdn to get events from the firehose.
        response = post("https://#{_connection["rdn_api_domain"]}.recoverydatabase.net/rest/getFireHose")
          .headers("api-key": _connection["rdn_api_key"])
          .payload(last_event_id: last_id, show_lender_events: true)

        events = response["meta_data"] || []

        # input field for configuration on the events the recipe is going to monitor
        monitored_event_types = input["monitored_event_types"]

        filtered = if monitored_event_types.include?("catch-all")
          # Catch-all: use all events from this poll, regardless of id or type
          events.sort_by { |e| e["event_id"].to_i }
        else
          events
            .select { |e| e["event_id"].to_i > last_id.to_i }
            .select { |e| monitored_event_types.include?(e["event_type"]) }
            .sort_by { |e| e["event_id"].to_i }
        end

        batch = filtered.first(max_events)
        remaining = filtered.drop(max_events)

        batch.each { |event| puts '\t>> Creating job for event: #{event}' }

        closure["cursor"] = if batch.any?
          batch.last["event_id"]
        else
          last_id
        end

        batch.each { |event| event["next_poll_id"] = closure["cursor"] }

        {
          events: batch,
          next_poll: closure,
          can_poll_more: remaining.any?
        }
      end,

      dedup: lambda do |event|
        event["event_id"]
      end,

      output_fields: lambda do |object_definitions|
        [
          {
            name: "event_type",
            type: "string"
          },
          {
            name: "case_id",
            type: "string"
          },
          {
            name: "old",
            type: "string"
          },
          {
            name: "new",
            type: "string"
          },
          {
            name: "occurred_at",
            type: "datetime"
          },
          {
            name: "additional",
            type: "string"
          },
          {
            name: "event_id",
            type: "string"
          },
          {
            name: "next_poll_id",
            type: "string"
          }
        ]
      end,

      sample_output: lambda do |connection, input|
        {
          event_type: "200",
          case_id: "2070886270",
          old: "",
          new: "Testing an update... testy test test test.",
          occurred_at: "2024-01-16T14:11:03-07:00",
          additional: "1193898583",
          event_id: "2167832443"
        }
      end
    }
  end
end

{
  title: "RDN Connector SDK",

  connection: {
    fields: [{name: "domain", label: "Domain", hint: "loanpro or your PSaaS name.", default: "loanpro", optional: false}, {name: "tenant_id", label: "Tenant ID", hint: "Please enter your Tenant ID here.", optional: false}, {name: "api_key", label: "API Key", hint: "You can find your API key in Settings > Company > API > Overview.", control_type: "password", optional: false}, {name: "rdn_api_domain", label: "RDN API Domain", hint: "The default is 'api'", control_type: "string", default: "api", optional: false}, {name: "rdn_api_key", label: "RDN API Key", hint: "You can find your RDN API key in Settings > Company > API > Overview.", control_type: "password", optional: false}],

    authorization: {
      type: "custom_auth",
      apply: lambda do |connection|
        headers(Authorization: "Bearer #{connection["api_key"]}")
        headers("Autopal-Instance-ID": connection["tenant_id"].to_s)
      end
    },

    base_uri: lambda do |connection|
      "https://#{connection["domain"]}.simnang.com/api/public/api/1/"
    end

  },

  test: lambda { |connection| post("Loans/Autopal.Search()?$top=1") },

  actions: # frozen_string_literal: true

{
  event_types: RdnActions.event_types,
  base_action: RdnActions.base_action
},

  triggers: # frozen_string_literal: true

{
  base_trigger: RdnTriggers.updated_case
},

  pick_lists: # frozen_string_literal: true

{
  rdn_event_types: lambda do
    [
      %w[100 100],
      %w[101 101],
      %w[200 200],
      %w[300 300],
      %w[301 301],
      %w[600 600],
      %w[601 601],
      %w[602 602],
      %w[603 603],
      %w[604 604],
      %w[605 605],
      %w[606 606],
      %w[707 707],
      %w[800 800],
      %w[816 816],
      %w[817 817],
      %w[818 818],
      ["Catch All", "catch-all"]
    ]
  end
},

  methods: {
    get_base_loan_information: lambda do |context, input, connection|
      input["case_id"]
      input["case_id_cf_id"]
      input["rdn_previous_case_id"]
      input_fields["rdn_last_updated_cf_id"]
      input_fields["rdn_last_updated_value"]

      filter_stmt = f "customFieldId eq {case_id_cf_id} and customFieldValue eq '{case_id}' and entityType eq 'Entity.LoanSettings'"
      filter_stmt_cf = f "customFieldId eq {rdn_previous_case_id} and entityType eq 'Entity.LoanSettings'&$select=customFieldValue"
      {"$filter": filter_stmt_cf}
      query_params = {"$filter": filter_stmt}

      endpoint = "CustomFieldValues"
      response = LoanProClient.request(
        context,
        method: :get,
        endpoint: "odata.svc/#{endpoint}",
        payload: query_params
      )

      cf_results = response["d"]["results"]

      {
        test: cf_results
      }
    end
  }
}
