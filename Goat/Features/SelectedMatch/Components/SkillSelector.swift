//
//  SkillSelector.swift
//  Goat
//
//  Created by Andre on 04/12/26.
//
import SwiftData
import SwiftUI

/// Painel interativo para registro e ajuste dos fundamentos (``Skills``) de um atleta em uma partida.
///
/// Exibe a identificação do jogador e controles de adição/subtração para cada habilidade em
/// ``AthleteMatches``, bloqueando edições automaticamente quando o status da partida é ``Status/closed``.
struct SkillSelector: View {
    /// Registro vinculável (`@Bindable`) de estatísticas do atleta na partida atual.
    @Bindable var skillAthlete: AthleteMatches

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    /// Diâmetro da foto no cabeçalho do painel.
    private var avatarSize: CGFloat {
        isIpadLayout ? 64 : 48
    }

    /// Diâmetro dos botões de ajuste de cada fundamento.
    private var controlSize: CGFloat {
        isIpadLayout ? 40 : 34
    }

    var body: some View {
        VStack(alignment: .leading, spacing: isIpadLayout ? 12 : 10) {
            HStack(spacing: 12) {
                Group {
                    if let photo = skillAthlete.athlete.athletePhoto,
                       let img = UIImage(data: photo) {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color.surfaceSecondary
                            Image(systemName: "person.fill")
                                .font(isIpadLayout ? .title2 : .body)
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                }
                .frame(width: avatarSize, height: avatarSize)
                .clipped()
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(skillAthlete.athlete.athleteName)
                        .font(isIpadLayout ? AppFonts.title2 : AppFonts.headline)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)

                    Text("#\(skillAthlete.athlete.shirtNumber) · \(skillAthlete.athlete.athletePosition.rawValue)")
                        .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
            }

            ForEach(Skills.allCases, id: \.self) { skill in
                let currentValue = Int(skillAthlete.skills[skill, default: 0])
                HStack(spacing: 12) {
                    Text(skill.rawValue)
                        .font(isIpadLayout ? AppFonts.headline : AppFonts.subheadline)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Spacer()

                    HStack(spacing: isIpadLayout ? 36 : 16) {
                        Button {
                            updateSkill(skill, by: -1)
                        } label: {
                            Circle()
                                .fill(Color.gray)
                                .frame(width: controlSize, height: controlSize)
                                .overlay {
                                    Image(systemName: "minus")
                                        .font(.system(size: isIpadLayout ? 16 : 14, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                }
                        }
                        .buttonStyle(.plain)
                        .disabled(skillAthlete.matches.status == .closed)
                        .opacity(skillAthlete.matches.status == .closed ? 0.5 : 1)

                        Text("\(currentValue)")
                            .font(isIpadLayout ? AppFonts.metricSmall : AppFonts.title2)
                            .monospacedDigit()
                            .frame(minWidth: 32)
                            .multilineTextAlignment(.center)

                        Button {
                            updateSkill(skill, by: 1)
                        } label: {
                            Circle()
                                .fill(Color.action)
                                .frame(width: controlSize, height: controlSize)
                                .overlay {
                                    Image(systemName: "plus")
                                        .font(.system(size: isIpadLayout ? 16 : 14, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                }
                        }
                        .buttonStyle(.plain)
                        .disabled(skillAthlete.matches.status == .closed)
                        .opacity(skillAthlete.matches.status == .closed ? 0.5 : 1)
                    }
                }
                .padding(.horizontal, isIpadLayout ? 16 : 14)
                .padding(.vertical, isIpadLayout ? 14 : 12)
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    /// Aplica uma variação ao fundamento do atleta, mantendo a contagem em zero ou acima.
    ///
    /// - Parameters:
    ///   - skill: Fundamento a ajustar. Se ainda não foi registrado, a contagem começa em zero.
    ///   - delta: Valor a somar à contagem. Valores negativos reduzem o total.
    private func updateSkill(_ skill: Skills, by delta: Double) {
        var updatedSkills = skillAthlete.skills
        let newValue = max(0, (updatedSkills[skill] ?? 0) + delta)
        updatedSkills[skill] = newValue
        skillAthlete.skills = updatedSkills
    }
}

#Preview {
    SkillSelector(skillAthlete: PreviewData.athleteMatches[0])
        .padding()
        .modelContainer(previewContainer)
}
