{
    get_base_loan_information: lambda do |context, input, connection|

        case_id = input["case_id"]
        case_id_cf_id = input["case_id_cf_id"]
        rdn_previous_case_id = input["rdn_previous_case_id"]
        rdn_last_updated_cf_id = input["rdn_last_updated_cf_id"]
        rdn_last_updated_value = input["rdn_last_updated_value"]

        filter_stmt = "customFieldId eq #{case_id_cf_id} and customFieldValue eq '#{case_id}' and entityType eq 'Entity.LoanSettings'"
        filter_stmt_cf = "customFieldId eq #{rdn_previous_case_id} and entityType eq 'Entity.LoanSettings'&$select=customFieldValue"
        query_params_cf = {"$filter": filter_stmt_cf}
        query_params = {"$filter": filter_stmt} 

        endpoint = "CustomFieldValues"
        
        response = LoanProApiClient.request(
            context,
            method: :get,
            endpoint: "odata.svc/#{endpoint}",
            payload: query_params
        )

        cf_results = response["d"]["results"]
        previous_rnd_case_id = None


        return {
            "test": cf_results
        }
    end
}