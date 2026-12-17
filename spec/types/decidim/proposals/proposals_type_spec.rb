# frozen_string_literal: true

require "spec_helper"

module Decidim
  module Proposals
    describe ProposalsType, type: :graphql do
      include_context "with a graphql class type"

      let(:model) { create(:proposal_component) }

      describe "proposals" do
        let!(:published_proposal) { create(:proposal, component: model) }

        let(:query) { "{ proposals { edges { node { id } } } }" }
        let(:ids) { response["proposals"]["edges"].map { |edge| edge["node"]["id"] } }

        context "when the proposal is hidden" do
          let!(:hidden_proposal) { create(:proposal, :hidden, component: model) }

          it "excludes the hidden proposal" do
            expect(ids).to eq([published_proposal.id.to_s])
          end
        end

        context "when the proposal has an amendment" do
          let!(:emendation) { create(:proposal, component: model) }

          before do
            create(:amendment, amendable: published_proposal, emendation:)
          end

          it "includes the amendable proposal but excludes the emendation" do
            expect(ids).to eq([published_proposal.id.to_s])
          end
        end

        context "when the proposal is unpublished" do
          let!(:draft_proposal) { create(:proposal, :draft, component: model) }

          it "excludes the unpublished proposal" do
            expect(ids).to eq([published_proposal.id.to_s])
          end
        end
      end
    end
  end
end
