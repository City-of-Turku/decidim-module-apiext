# frozen_string_literal: true

module Decidim
  module Apiext
    module RecursionAnalyzerExtensions
      extend ActiveSupport::Concern

      included do
        private

        def recursion_threshold
          4
        end
      end
    end
  end
end
