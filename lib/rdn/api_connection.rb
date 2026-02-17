{
    fields: [
        {
            name: "rdn_api_domain",
            label: "RDN API Domain",
            hint: "The default is 'api'",
            control_type: "string",
            default: 'api',
            optional: false
        },
        {
            name: "rdn_api_key",
            label: "RDN API Key",
            hint: "You can find your RDN API key in Settings > Company > API > Overview.",
            control_type: "password",
            optional: false
      }
    ]
}