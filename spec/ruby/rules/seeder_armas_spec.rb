# frozen_string_literal: true

require_relative "../spec_helper"

# O Seeder recria as armas a partir dos JSON, com propósito e empunhadura.
RSpec.describe Tormenta20::Seeder do
  let(:armas) { Tormenta20::Models::Arma }

  def reseed_armas
    armas.transaction do
      armas.connection.execute("DELETE FROM armas")
      Thread.current[:tormenta20_seeding] = true
      described_class.send(:seed_armas)
      yield
      raise ActiveRecord::Rollback
    ensure
      Thread.current[:tormenta20_seeding] = false
    end
  end

  it "importa todas as armas com propósito e empunhadura" do
    total = armas.count

    reseed_armas do
      expect(armas.count).to eq(total)
      expect(armas.find("adaga")).to have_attributes(purpose: "corpo_a_corpo", grip: "leve", category: "simples")
      expect(armas.find("arco_longo")).to have_attributes(purpose: "distancia", grip: "duas_maos")
    end

    expect(armas.count).to eq(total)
  end
end
