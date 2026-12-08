# Serves the default site with `expires_in 1.hour, private: true`. Rails drops
# the :private key from the cache_control hash for this call.
# See spec/sitepress/digested_resources_spec.rb.
class ExpiresExplicitPrivateController < Sitepress::SiteController
  before_action { expires_in 1.hour, private: true }
end
