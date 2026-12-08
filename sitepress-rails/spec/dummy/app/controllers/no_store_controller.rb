# Serves the default site with `Cache-Control: no-store`, set before Sitepress
# runs. See spec/sitepress/binary_resource_caching_spec.rb.
class NoStoreController < Sitepress::SiteController
  before_action { response.cache_control[:no_store] = true }
end
