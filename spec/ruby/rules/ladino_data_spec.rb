# frozen_string_literal: true

require_relative "../spec_helper"

# Ladino — Tormenta20 Jogo do Ano, p. 72–74 e Heróis de Arton, p. 44–45 e 71–72.
RSpec.describe "dados do Ladino" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.fetch("value")
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }

  let(:ladino) { Tormenta20::Models::Classe.find_by(id: "ladino") }

  it "custos em PM conferem com o livro" do
    expect(pm("assassinar")).to eq(3)
    expect(pm("oportunismo")).to eq(2)
    expect(pm("contatos_no_submundo")).to eq(2)
    expect(pm("assassino_em_serie")).to eq(2)
    expect(pm("rei_do_crime")).to eq(6)
    expect(pm("vestido_para_a_ocasiao")).to eq(1)
  end

  it "Oportunismo exige o 6º nível de ladino" do
    expect(hard("oportunismo")).to eq([{ "type" => "character_lvl", "sub_type" => "hard", "value" => 6 }])
  end

  it "Gatuno não tem pré-requisito e dá +2 em Atletismo" do
    expect(hard("gatuno")).to be_empty
    expect(poder("gatuno").effects).to include("type" => "skill_improvement", "skill" => "atletismo", "value" => 2)
  end

  it "Veneno Potente aumenta a CD em +5 e pede Ofício (alquimista)" do
    expect(poder("veneno_potente").description).to include("+5")
    expect(hard("veneno_potente")).to eq([{ "type" => "skill_training", "sub_type" => "hard", "skill" => "oficio_alquimista" }])
  end

  it "a habilidade do 8º nível se chama Olhos nas Costas" do
    expect(poder("olho_nas_costas").name).to eq("Olhos nas Costas")
  end

  it "Contatos no Submundo substitui Integrante de Guilda, da edição anterior" do
    expect(ladino.powers).to include("contatos_no_submundo")
    expect(ladino.powers).not_to include("integrante_de_guilda")
    expect(poder("integrante_de_guilda")).to be_nil
  end

  it "os poderes de ladino do Heróis de Arton existem e estão na lista da classe" do
    herois = %w[
      ameaca_brutal assassino_em_serie ataque_furtivo_letal bombardeiro_furtivo chefe_de_gangue conhecimento_anatomico
      enganar_os_olhos finta_acrobatica improvisacao_arcana investida_rasteira mestre_assassino mestre_envenenador
      papo_furado precisao_furtiva rei_do_crime sabotagem_corrosiva senhor_do_submundo truque_de_palco truque_do_chapeu
      vestido_para_a_ocasiao
    ]
    expect(herois - ladino.powers).to be_empty
    expect(ladino.powers.reject { |id| poder(id) }).to be_empty
    expect(herois.map { |id| poder(id).livro_id }.uniq).to eq(["herois_de_arton"])
  end

  it "o Ventanista troca A Pessoa Certa para o Trabalho por O Grande Golpe no 20º nível" do
    diff = Tormenta20::Models::ClasseVariante.find_by(id: "ventanista").diffs.find { |d| d["nivel"] == 20 }
    expect(diff["remove"]).to eq(["a_pessoa_certa_para_o_trabalho"])
  end
end
