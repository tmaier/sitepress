# Serves the default site with `expires_in 1.hour`, which Rails sends as
# private by default. See spec/sitepress/digested_resources_spec.rb.
class ExpiresPrivateController < Sitepress::SiteController
  before_action { expires_in 1.hour }
end
