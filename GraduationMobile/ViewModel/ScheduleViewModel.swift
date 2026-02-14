//
//  ScheduleViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/16.
//

import Foundation
import SwiftUI
import Firebase
import FirebaseAuth
struct WeekPlan: Identifiable,Hashable {
    let id = UUID()
    let title: String
    let sessions: [String]
    func toDictionary() -> [String:Any]{
        return [
            "title":title,
            "sessions":sessions
        ]
    }
}
struct AIResponse: Decodable {
    let text: String
}
@MainActor
class ScheduleViewModel:ObservableObject{
    @Published var planText = ""
    @Published var isLoading = false
    @Published var plans: [WeekPlan] = []
    private let service = AIService()
    
    func getPlanText(weight:String,weightLoss:Int,month:String,year:String,session:Int,time:Int) async {
        isLoading = true
        do {
            planText = try await service.sendMessage(
                message: """
                あなたは指示に厳密に従うAIです。
                以下の条件を1文字も変更せず、余計な文章を一切追加せずに出力してください。

                【入力パラメータ】
                year = \(year)
                weight = \(weight)
                weightLoss = \(weightLoss)
                month = \(month)
                session = \(session)
                time = \(time)

                【週数計算ルール（厳守）】
                - 1ヶ月 = 4週間
                - 総週数 = month × 4
                - 指定された週数分のみを出力すること

                【タスク】
                「{year}で体重{weight}kgから{weightLoss}kg減らすことを目標として{month}のランニング計画」を作成してください。
                週{session}回、1回{time}分とします。

                【厳守ルール】
                - 導入文・説明文・注意書きは禁止
                - スケジュールのみを出力
                - 出力は必ず JSON 形式
                - key は必ず "text" のみ
                - 改行・空行・記号の数を厳密に守ること
                - 「n週目」の直後は改行2回
                - 各トレーニング内容の文末は改行1回
                - 各セッションには必ず距離を記載
                - 各週の構造はサンプルと完全一致させる
                - 文言を言い換えたり省略したりしないこと
                - 出力に ``` が1文字でも含まれていた場合は失敗とみなす
                【出力フォーマット（完全固定）】
                {
                  "text": "1週目\n\n\nセッション1 (2KM): ...（以下略、週構造サンプルを基準として month×4 週分まで出力）"
                }

                """
            )
            
            let tmp = "(週1)\n\n\nセッション1: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 会話ができる程度のペースで楽なジョギング. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション2: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): ジョギング (3分) とウォーキング (2分) を繰り返す (4セット). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション3: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 会話ができる程度のペースで楽なジョギング. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n(週2)\n\n\nセッション1: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): ジョギング (4分) とウォーキング (1分) を繰り返す (4セット). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション2: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 会話ができる程度のペースで楽なジョギング. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション3: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): ジョギング (5分) とウォーキング (1分) を繰り返す (3セット), 最後にジョギング (2分). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n(週3)\n\n\nセッション1: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 会話ができる程度のペースで楽なジョギング. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション2: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): ジョギング (8分), ウォーキング (2分), ジョギング (8分), ウォーキング (2分). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション3: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 楽なジョギング (15分), 少しペースを上げて走る (3分), 楽なジョギング (2分). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n(週4)\n\n\nセッション1: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 会話ができる程度のペースで楽なジョギング. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション2: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): ジョギング (10分), ウォーキング (2分), ジョギング (8分). クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\nセッション3: ウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分). メインラン (20分): 楽なジョギング (20分) を目指す. クールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)"
            plans = parseAIResult(planText.count > 0 ? planText : tmp)
        } catch {
            planText = "Lỗi tải dữ liệu"
        }
        isLoading = false
    }
    func getPlanTextMarathon(level : String,session:Int,timeRunning:Int) async {
        isLoading = true
        do {
            planText = try await service.sendMessage(
                message: """
                あなたはフォーマット厳守専用AIです。
                以下のルールに1文字でも違反した場合、出力は失敗とみなされます。

                【入力】
                level = \(level)
                session = \(session)
                timeRunning = \(timeRunning)

                【タスク】
                \(level)向けのマラソン練習を目標として「1ヶ月（4週間）」のランニング計画を作成してください。
                週\(session)回、1回\(timeRunning)分とします。

                【絶対厳守ルール】
                - 導入文・説明文・注意文は禁止
                - 出力はスケジュールのみ
                - 出力形式は **必ず JSON**
                - key は **"text" のみ**
                - ``` やコードブロック記号を含めてはいけない
                - 余分な空白・記号・文章は禁止
                - 表記はすべて日本語
                - 「n週目」は **必ず算用数字（1週目〜4週目）**
                - 「n週目」の直後は **改行2回**
                - 各セッションは **1行**
                - 各セッション文末は **改行1回**
                - 各セッションには必ず距離を含める（例：セッション1 (2KM)）
                - セッション番号は週ごとに **1から開始**
                - 書式・構造・順序を変更してはいけない

                【固定構造（例）】
                {
                  "text": "1週目\n\nセッション1 (2KM): ...\nセッション2 (2KM): ...\nセッション3 (2KM): ...\n\n2週目\n\nセッション1 (2.5KM): ...\nセッション2 (2.5KM): ...\nセッション3 (2.5KM): ...\n\n3週目\n\nセッション1 (3KM): ...\nセッション2 (3KM): ...\nセッション3 (3KM): ...\n\n4週目\n\nセッション1 (3.5KM): ...\nセッション2 (3.5KM): ...\nセッション3 (3.5KM): ..."
                }

                【重要】
                - 上記構造を完全に維持すること
                - 文言を言い換えたり、省略したりしないこと
                - 失敗した場合は何も出力しないこと

                """
            )
            
            let tmp = "1週目\n\n\nセッション1 (2.5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (5分), 会話ができる程度のペースで楽なジョギング (5分) を5回繰り返す\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\nセッション2 (3KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (4分), 会話ができる程度のペースで楽なジョギング (6分) を5回繰り返す\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n2週目\n\n\nセッション3 (3.5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (3分), 会話ができる程度のペースで楽なジョギング (7分) を5回繰り返す\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\nセッション4 (4KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (2分), 会話ができる程度のペースで楽なジョギング (8分) を5回繰り返す\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n3週目\n\n\nセッション5 (4.5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (5分), 会話ができる程度のペースで楽なジョギング (20分), ウォーキング (5分), 会話ができる程度のペースで楽なジョギング (20分)\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\nセッション6 (5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): ウォーキング (5分), 会話ができる程度のペースで楽なジョギング (45分)\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\n4週目\n\n\nセッション7 (5.5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): 会話ができる程度のペースで楽なジョギング (50分)\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)\n\nセッション8 (5.5KM)\nウォームアップ (5分): ウォーキング (2分), 軽いジョギングと動的ストレッチ (3分)\nメインラン (50分): 会話ができる程度のペースで楽なジョギング (50分)\nクールダウン (5分): ウォーキング (2分), 静的ストレッチ (3分)"
            plans = parseAIResult(planText.count > 0 ? planText : tmp)
        } catch {
            planText = "データエラー"
        }
        isLoading = false
    }
    func parseAIResult(_ input: String) -> [WeekPlan] {

        var results: [WeekPlan] = []

        // 1️⃣ Clean input
        var cleaned = input.trimmingCharacters(in: .whitespacesAndNewlines)

        // 2️⃣ Remove ``` nếu AI lỡ sinh
        cleaned = cleaned.replacingOccurrences(
            of: "^```[a-zA-Z]*\\n|```$",
            with: "",
            options: .regularExpression
        )

        // 3️⃣ Nếu là JSON → decode
        if cleaned.first == "{" {
            if let data = cleaned.data(using: .utf8),
               let decoded = try? JSONDecoder().decode(AIResponse.self, from: data) {
                cleaned = decoded.text
            }
        }

        // 4️⃣ Normalize newline
        let normalizedText = cleaned
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "\\t", with: "\t")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // 5️⃣ Regex tuần
        let weekRegex = try! NSRegularExpression(
            pattern: "(\\d週目)([\\s\\S]*?)(?=\\d週目|$)"
        )

        let sessionRegex = try! NSRegularExpression(
            pattern: "(セッション\\d+[\\s\\S]*?)(?=セッション\\d+|$)"
        )

        let weekMatches = weekRegex.matches(
            in: normalizedText,
            range: NSRange(normalizedText.startIndex..., in: normalizedText)
        )

        for weekMatch in weekMatches {
            guard
                let titleRange = Range(weekMatch.range(at: 1), in: normalizedText),
                let contentRange = Range(weekMatch.range(at: 2), in: normalizedText)
            else { continue }

            let title = String(normalizedText[titleRange])
            let content = String(normalizedText[contentRange])

            let sessionMatches = sessionRegex.matches(
                in: content,
                range: NSRange(content.startIndex..., in: content)
            )

            let sessions: [String] = sessionMatches.compactMap { match in
                guard let r = Range(match.range(at: 1), in: content) else {
                    return nil
                }

                return content[r]
                    .replacingOccurrences(of: "\"", with: "")
                    .replacingOccurrences(of: "`", with: "")
                    .replacingOccurrences(of: "}", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }

            results.append(
                WeekPlan(title: title, sessions: sessions)
            )
        }

        return results
    }
    func getAgeGroup(for age: Int) -> String {
        switch age {
        case 0...9:
            return "0-9"
        case 10...19:
            return "10-19"
        case 20...29:
            return "20-29"
        case 30...39:
            return "30-39"
        case 40...49:
            return "40-49"
        case 50...59:
            return "50-59"
        default:
            return "60+"
        }
    }
    func settingSchedule(plans :[WeekPlan],user:User,age:Int,practiceSession:Int,practiceTime:Int,level:String)async throws{
        let db = Firestore.firestore()
        let weekDictionaries = plans.map { $0.toDictionary() }
        let ageGroup = getAgeGroup(for: age)
        let data: [String: Any] = [
                "email": user.email ?? "",
                "hasSetupProfile": true,
                "createdAt": FieldValue.serverTimestamp(),
                "plan": plans.map { $0.toDictionary() },
                "age":age,
                "ageGroup":ageGroup,
                "practiceSession":practiceSession,
                "practiceTime":practiceTime,
                "level" : level,
                "individual":0,
                "maxDistance":0,
                "maxTempStreak":0,
                "avatarUrl":"https://firebasestorage.googleapis.com/v0/b/habrun-a9761.firebasestorage.app/o/avatars%2Fuser.jpg?alt=media&token=9cbe68ca-708a-4bcb-aa29-3b0cb3c5ae04",
                "weekMaxStep":0,
                "weekMaxStepChallenge":0
//                Hard code
               
                
        ]
        print("Data to Firebase: \(data)")
        try await db.collection("users")
            .document(user.uid)
            .setData(data, merge: true)

    }
}
