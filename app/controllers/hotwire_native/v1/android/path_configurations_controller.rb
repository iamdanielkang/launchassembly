class HotwireNative::V1::Android::PathConfigurationsController < ActionController::Base
  def show
    render json:
      {
        "settings": {},
        "rules": [
          {
            "patterns": [
              ".*"
            ],
            "properties": {
              "context": "default",
              "pull_to_refresh_enabled": true
            }
          },
          {
            "patterns": [
              "/login$"
            ],
            "properties": {
              "context": "default",
              "presentation": "replace"
            }
          },
          {
            "patterns": [
              "/new$",
              "/edit$"
            ],
            "properties": {
              "context": "modal",
              "pull_to_refresh_enabled": false
            }
          },
          {
            "patterns": [
              "/super_admin$",
              "/super_admin/leads$"
            ],
            "properties": {
              "presentation": "replace_root",
              "pull_to_refresh_enabled": true
            }
          }
        ]
      }
  end
end
