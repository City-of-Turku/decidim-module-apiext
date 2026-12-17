# frozen_string_literal: true

module Decidim
  module Apiext
    module ProposalListHelperExtensions
      extend ActiveSupport::Concern

      included do
        def query_scope
          super.published.not_hidden.only_amendables
        end
      end
    end
  end
end
