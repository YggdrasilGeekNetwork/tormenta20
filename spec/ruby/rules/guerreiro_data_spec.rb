# frozen_string_literal: true

require_relative "../spec_helper"

# Guerreiro — Tormenta20 Jogo do Ano, p. 64–66 e Heróis de Arton, p. 68–69.
RSpec.describe "dados do Guerreiro" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def pm(id) = poder(id).costs.find { |c| c["type"] == "PM" }&.fetch("value")
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }

  let(:guerreiro) { Tormenta20::Models::Classe.find_by(id: "guerreiro") }

  it "custos em PM conferem com o livro" do
    expect(pm("durao")).to eq(3)
    expect(pm("golpe_de_raspao")).to eq(2)
    expect(pm("romper_resistencias")).to eq(1)
    expect(pm("ataque_extra")).to eq(2)
  end

  it "Golpe Pessoal exige o 5º nível de guerreiro" do
    expect(hard("golpe_pessoal")).to eq([{ "type" => "character_lvl", "sub_type" => "hard", "value" => 5 }])
  end

  it "Golpe Pessoal lista os efeitos do livro com seus custos" do
    options = poder("golpe_pessoal").effects["options"].to_h { |o| [o["id"], o["cost"]] }
    expect(options).to eq(
      "amplo" => 3, "atordoante" => 2, "brutal" => 1, "conjurador" => 1, "destruidor" => 2, "a_distancia" => 1,
      "elemental" => 2, "impactante" => 1, "letal" => 2, "penetrante" => 1, "preciso" => 1, "qualquer_arma" => 1,
      "ricocheteante" => 1, "teleguiado" => 1, "lento" => -2, "perto_da_morte" => -2, "sacrificio" => -2,
      # Novos Efeitos de Golpe Pessoal (Heróis de Arton, p. 68)
      "avanco" => 1, "brando" => 0, "carregado" => 1, "sequencial" => 2, "sifao" => 2, "golpe_de_abertura" => -2,
      "truque_secreto" => -2
    )
  end

  it "Planejamento Marcial pede Guerra como perícia treinada" do
    expect(hard("planejamento_marcial")).to include("type" => "skill_training", "sub_type" => "hard", "skill" => "guerra")
  end

  it "os poderes de guerreiro do Heróis de Arton estão na lista da classe" do
    herois = %w[
      analise_tatica arremesso_de_investida bloqueio_brutal corte_agil criar_oportunidade defesa_estrategica
      determinacao_inabalavel estrategista_inspirador executor fender_defesas inercia_do_aco_guerreiro
      investida_ricochete manobra_dupla mente_disciplinada operacoes_combinadas ordens_de_engajamento
      recuperar_folego resiliencia_marcial soldado_de_infantaria velho_de_guerra xadrez_de_batalha
    ]
    expect(herois - guerreiro.powers).to be_empty
    expect(guerreiro.powers.reject { |id| poder(id) }).to be_empty
  end

  it "Aumento de Atributo dá +1, uma vez por patamar por atributo, em todas as classes" do
    Tormenta20::Models::Poder.where("id LIKE 'aumento_de_atributo%'").find_each do |aumento|
      expect(aumento.description).to(include("+1 em um atributo").and(include("uma vez por patamar")), aumento.id)
    end
  end
end
