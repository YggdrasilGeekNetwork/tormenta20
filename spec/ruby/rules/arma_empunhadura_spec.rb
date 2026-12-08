# frozen_string_literal: true

require_relative "../spec_helper"

# Propósito e empunhadura das armas (Tormenta20 Jogo do Ano, tabela de armas, p. 144–145).
RSpec.describe Tormenta20::Models::Arma do
  def arma(id) = described_class.find_by(id: id)

  it "marca corpo a corpo e distância" do
    expect(%w[adaga lanca machadinha espada_longa montante].map { |id| arma(id).purpose }).to all(eq("corpo_a_corpo"))
    expect(%w[arco_longo azagaia besta_leve funda].map { |id| arma(id).purpose }).to all(eq("distancia"))
  end

  it "arma corpo a corpo arremessável continua corpo a corpo" do
    %w[adaga lanca machadinha].each do |id|
      expect(arma(id)).to be_melee, id
      expect(arma(id)).to be_throwable, id
    end
    expect(arma("espada_longa")).not_to be_throwable
    expect(arma("azagaia")).not_to be_melee
  end

  it "marca armas de duas mãos" do
    expect(%w[montante machado_de_guerra alabarda arco_longo].map { |id| arma(id).two_handed? }).to all(be(true))
    expect(%w[espada_longa adaga].map { |id| arma(id).two_handed? }).to all(be(false))
    expect(arma("adaga").grip).to eq("leve")
  end
end
