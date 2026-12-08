# Serves the default site with a raw `Cache-Control: no-store` header, set
# before Sitepress runs. See spec/sitepress/binary_resource_caching_spec.rb.
class RawNoStoreController < Sitepress::SiteController
  before_action { response.headers["Cache-Control"] = "no-store" }
end
