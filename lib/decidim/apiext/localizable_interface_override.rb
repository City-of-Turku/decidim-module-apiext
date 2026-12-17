# frozen_string_literal: true

module Decidim
  module Apiext
    module LocalizableInterfaceOverride
      extend ActiveSupport::Concern

      included do
        # This is a temporary fix for the issue described in #18360.
        # Remove once fixed upstream in Decidim.
        def coordinates
          return if object.latitude.nil? || object.longitude.nil?

          [object.latitude, object.longitude]
        end
      end
    end
  end
end
