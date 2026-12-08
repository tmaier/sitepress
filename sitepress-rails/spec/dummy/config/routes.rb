Rails.application.routes.draw do
  get "/baseline/render", to: "baseline#show"

  scope "secondary" do
    sitepress_pages controller: "secondary", as: :secondary_page
  end

  scope "cached" do
    sitepress_pages controller: "cached", as: :cached_page
  end

  scope "expires-private" do
    sitepress_pages controller: "expires_private", as: :expires_private_page
  end

  scope "expires-explicit-private" do
    sitepress_pages controller: "expires_explicit_private", as: :expires_explicit_private_page
  end

  scope "no-store" do
    sitepress_pages controller: "no_store", as: :no_store_page
  end

  scope "raw-private" do
    sitepress_pages controller: "raw_private", as: :raw_private_page
  end

  scope "raw-no-store" do
    sitepress_pages controller: "raw_no_store", as: :raw_no_store_page
  end

  sitepress_pages
end
