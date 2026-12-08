# Serves the default site with a raw `Cache-Control: private, max-age=60`
# header, set before Sitepress runs. See spec/sitepress/binary_resource_caching_spec.rb.
class RawPrivateController < Sitepress::SiteController
  before_action { response.headers["Cache-Control"] = "private, max-age=60" }
end
