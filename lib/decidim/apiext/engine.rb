# frozen_string_literal: true

module Decidim
  module Apiext
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::Apiext

      rake_tasks do
        load File.expand_path("../../tasks/upgrade.rake", __dir__)
      end

      initializer "decidim_apiext.add_customizations", before: "decidim_comments.query_extensions" do
        config.to_prepare do
          # commands
          ::Decidim::Budgets::Admin::UpdateProject.include(UpdateProjectExtensions)

          # core functions
          ::Decidim::Proposals::ProposalListHelper.include(
            ::Decidim::Apiext::ProposalListHelperExtensions
          )

          # presenters
          ::Decidim::Log::UserPresenter.include(UserPresenterExtensions)

          ::Decidim::Core::LocalizableInterface.include(
            ::Decidim::Apiext::LocalizableInterfaceOverride
          )

          ::Decidim::Api::RecursionAnalyzer.include(RecursionAnalyzerExtensions)
          ::Decidim::Core::AuthorInterface.include(AuthorInterfaceExtensions)
          ::Decidim::Comments::CommentableInterface.include(CommentableInterfaceExtensions)
          ::Decidim::Budgets::ProjectType.singleton_class.prepend(ProjectTypeAuthorizationExtensions)
          ::Decidim::Budgets::BudgetType.include(
            ::Decidim::Apiext::BudgetTypeExtensions
          )
          ::Decidim::Budgets::ProjectType.include(
            ::Decidim::Apiext::ProjectTypeExtensions
          )
          ::Decidim::Accountability::ResultType.include(
            ::Decidim::Apiext::ResultTypeExtensions
          )

          if Decidim.module_installed?(:accountability)
            # permissions
            Decidim::Accountability::Permissions.include(AccountabilityPermissionsExtensions)
          end

          if Decidim.module_installed?(:budgets)
            # permissions
            Decidim::Budgets::Permissions.include(BudgetsPermissionsExtensions)
          end
          ::Decidim::Proposals::ProposalMutationType.include(::Decidim::Apiext::ProposalMutationTypeExtensions)
        end
      end

      initializer "decidim_apiext.mutation_and_query_extensions", after: "decidim.graphql_api" do
        Decidim::Api::QueryType.include(::Decidim::Apiext::QueryExtensions)
        Decidim::Core::ComponentInterface.include(
          Decidim::Apiext::ComponentInterfaceExtensions
        )
      end

      initializer "decidim_apiext.register_mutations",
                  before: "decidim_api.graphiql" do
        registry = Decidim::MutationRegistry.instance

        [
          Decidim::Budgets::BudgetsMutationType,
          Decidim::Accountability::AccountabilityMutationType
        ].map do |mutation_type|
          raise NameError, "#{mutation_type} is already registered" if registry.mutation_types.include?(mutation_type)

          registry.register(mutation_type)
        end
      end
    end
  end
end
