//
//  SignupView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/12.
//

import SwiftUI
import FirebaseAuth
struct JapanesePrefecture:Hashable {
    let code: Int          // The Prefecture Code (used in APIs, 1 to 47)
    let englishName: String  // The common English name
    let romajiName: String   // The Romaji (Latinized) name
    let kanjiName: String    // The Kanji name (Japanese characters)
}
enum SignupField {
    case email, password, username
}
struct SignupView: View {
    @StateObject private var viewModel = RegistrationViewModel()
    @StateObject private var viewModelContent = ContentViewModel()
    
    //   Japanese Prefecture
    let japanesePrefectures: [JapanesePrefecture] = [
        // Hokkaido Region
        JapanesePrefecture(code: 1, englishName: "Hokkaido", romajiName: "Hokkaido", kanjiName: "北海道"),
        
        // Tohoku Region
        JapanesePrefecture(code: 2, englishName: "Aomori", romajiName: "Aomori", kanjiName: "青森県"),
        JapanesePrefecture(code: 3, englishName: "Iwate", romajiName: "Iwate", kanjiName: "岩手県"),
        JapanesePrefecture(code: 4, englishName: "Miyagi", romajiName: "Miyagi", kanjiName: "宮城県"),
        JapanesePrefecture(code: 5, englishName: "Akita", romajiName: "Akita", kanjiName: "秋田県"),
        JapanesePrefecture(code: 6, englishName: "Yamagata", romajiName: "Yamagata", kanjiName: "山形県"),
        JapanesePrefecture(code: 7, englishName: "Fukushima", romajiName: "Fukushima", kanjiName: "福島県"),
        
        // Kanto Region
        JapanesePrefecture(code: 8, englishName: "Ibaraki", romajiName: "Ibaraki", kanjiName: "茨城県"),
        JapanesePrefecture(code: 9, englishName: "Tochigi", romajiName: "Tochigi", kanjiName: "栃木県"),
        JapanesePrefecture(code: 10, englishName: "Gunma", romajiName: "Gunma", kanjiName: "群馬県"),
        JapanesePrefecture(code: 11, englishName: "Saitama", romajiName: "Saitama", kanjiName: "埼玉県"),
        JapanesePrefecture(code: 12, englishName: "Chiba", romajiName: "Chiba", kanjiName: "千葉県"),
        JapanesePrefecture(code: 13, englishName: "Tokyo", romajiName: "Tokyo", kanjiName: "東京都"),
        JapanesePrefecture(code: 14, englishName: "Kanagawa", romajiName: "Kanagawa", kanjiName: "神奈川県"),
        
        // Chubu Region
        JapanesePrefecture(code: 15, englishName: "Niigata", romajiName: "Niigata", kanjiName: "新潟県"),
        JapanesePrefecture(code: 16, englishName: "Toyama", romajiName: "Toyama", kanjiName: "富山県"),
        JapanesePrefecture(code: 17, englishName: "Ishikawa", romajiName: "Ishikawa", kanjiName: "石川県"),
        JapanesePrefecture(code: 18, englishName: "Fukui", romajiName: "Fukui", kanjiName: "福井県"),
        JapanesePrefecture(code: 19, englishName: "Yamanashi", romajiName: "Yamanashi", kanjiName: "山梨県"),
        JapanesePrefecture(code: 20, englishName: "Nagano", romajiName: "Nagano", kanjiName: "長野県"),
        JapanesePrefecture(code: 21, englishName: "Gifu", romajiName: "Gifu", kanjiName: "岐阜県"),
        JapanesePrefecture(code: 22, englishName: "Shizuoka", romajiName: "Shizuoka", kanjiName: "静岡県"),
        JapanesePrefecture(code: 23, englishName: "Aichi", romajiName: "Aichi", kanjiName: "愛知県"),
        
        // Kansai/Kinki Region
        JapanesePrefecture(code: 24, englishName: "Mie", romajiName: "Mie", kanjiName: "三重県"),
        JapanesePrefecture(code: 25, englishName: "Shiga", romajiName: "Shiga", kanjiName: "滋賀県"),
        JapanesePrefecture(code: 26, englishName: "Kyoto", romajiName: "Kyoto", kanjiName: "京都府"),
        JapanesePrefecture(code: 27, englishName: "Osaka", romajiName: "Osaka", kanjiName: "大阪府"),
        JapanesePrefecture(code: 28, englishName: "Hyogo", romajiName: "Hyogo", kanjiName: "兵庫県"),
        JapanesePrefecture(code: 29, englishName: "Nara", romajiName: "Nara", kanjiName: "奈良県"),
        JapanesePrefecture(code: 30, englishName: "Wakayama", romajiName: "Wakayama", kanjiName: "和歌山県"),
        
        // Chugoku Region
        JapanesePrefecture(code: 31, englishName: "Tottori", romajiName: "Tottori", kanjiName: "鳥取県"),
        JapanesePrefecture(code: 32, englishName: "Shimane", romajiName: "Shimane", kanjiName: "島根県"),
        JapanesePrefecture(code: 33, englishName: "Okayama", romajiName: "Okayama", kanjiName: "岡山県"),
        JapanesePrefecture(code: 34, englishName: "Hiroshima", romajiName: "Hiroshima", kanjiName: "広島県"),
        JapanesePrefecture(code: 35, englishName: "Yamaguchi", romajiName: "Yamaguchi", kanjiName: "山口県"),
        
        // Shikoku Region
        JapanesePrefecture(code: 36, englishName: "Tokushima", romajiName: "Tokushima", kanjiName: "徳島県"),
        JapanesePrefecture(code: 37, englishName: "Kagawa", romajiName: "Kagawa", kanjiName: "香川県"),
        JapanesePrefecture(code: 38, englishName: "Ehime", romajiName: "Ehime", kanjiName: "愛媛県"),
        JapanesePrefecture(code: 39, englishName: "Kochi", romajiName: "Kochi", kanjiName: "高知県"),
        
        // Kyushu and Okinawa Region
        JapanesePrefecture(code: 40, englishName: "Fukuoka", romajiName: "Fukuoka", kanjiName: "福岡県"),
        JapanesePrefecture(code: 41, englishName: "Saga", romajiName: "Saga", kanjiName: "佐賀県"),
        JapanesePrefecture(code: 42, englishName: "Nagasaki", romajiName: "Nagasaki", kanjiName: "長崎県"),
        JapanesePrefecture(code: 43, englishName: "Kumamoto", romajiName: "Kumamoto", kanjiName: "熊本県"),
        JapanesePrefecture(code: 44, englishName: "Oita", romajiName: "Oita", kanjiName: "大分県"),
        JapanesePrefecture(code: 45, englishName: "Miyazaki", romajiName: "Miyazaki", kanjiName: "宮崎県"),
        JapanesePrefecture(code: 46, englishName: "Kagoshima", romajiName: "Kagoshima", kanjiName: "鹿児島県"),
        JapanesePrefecture(code: 47, englishName: "Okinawa", romajiName: "Okinawa", kanjiName: "沖縄県")
    ]
    @Environment(\.dismiss) var dismiss
    @FocusState private var focusedField: SignupField?
    var body: some View {
        NavigationStack{
            VStack{
                
                logoSection
                //                VStack(alignment:.leading){
                //                    TextField("メール",text: $viewModel.email)
                //                        .padding()
                //                        .overlay(
                //                            RoundedRectangle(cornerRadius: 8)
                //                                .stroke(Color.gray, lineWidth: 1)
                //                        )
                //                        .padding(.horizontal,16)
                //                        .padding(.bottom,20)
                //                    if let error = viewModel.emailSignupError {
                //                        Text(error)
                //                            .foregroundColor(.red)
                //                            .font(.caption)
                //                            .padding(.horizontal, 16)
                //                            .fontWeight(.bold)
                //                            .padding(.bottom,10)
                //                    }
                //                    SecureField("パスワード",text: $viewModel.password)
                //                        .padding()
                //                        .overlay(
                //                            RoundedRectangle(cornerRadius: 8)
                //                                .stroke(Color.gray, lineWidth: 1)
                //                        )
                //                        .padding(.horizontal,16)
                //                        .padding(.bottom,20)
                //                    if let error = viewModel.passwordSignupError {
                //                        Text(error)
                //                            .foregroundColor(.red)
                //                            .font(.caption)
                //                            .padding(.horizontal, 16)
                //                            .fontWeight(.bold)
                //                            .padding(.bottom,10)
                //                    }
                //                    TextField("名前",text: $viewModel.username)
                //                        .padding()
                //                        .overlay(
                //                            RoundedRectangle(cornerRadius: 8)
                //                                .stroke(Color.gray, lineWidth: 1)
                //                        )
                //                        .padding(.horizontal,16)
                //                        .padding(.bottom,20)
                //                    if let error = viewModel.usernameError {
                //                        Text(error)
                //                            .foregroundColor(.red)
                //                            .font(.caption)
                //                            .padding(.horizontal, 16)
                //                            .fontWeight(.bold)
                //                            .padding(.bottom,10)
                //                    }
                //                }
                
                //                Menu {
                //                    ForEach(japanesePrefectures, id: \.self) { option in
                //                        Button(option.kanjiName) {
                //                            viewModel.selectedPrefecture = option.kanjiName
                //                        }
                //                    }
                //                } label: {
                //                    HStack {
                //                        Text(viewModel.selectedPrefecture)
                //                        Spacer()
                //                        Image(systemName: "arrow.down.circle.fill")
                //
                //                    }
                //                    .padding()
                //                    .frame(maxWidth: .infinity)
                //                    .foregroundColor(Color.black)
                //                    .background(Color.white)
                //                    .cornerRadius(8)
                //                    .overlay {
                //                        RoundedRectangle(cornerRadius: 8).stroke(Color.gray,lineWidth: 1)
                //                    }
                //                }
                //                .padding(.horizontal,16)
                //                .padding(.bottom,20)
                VStack(spacing:18){
                    VStack(alignment: .leading, spacing: 4) {
                        inputField(hasError: viewModel.emailSignupError != nil,
                                   isFocused: focusedField == .email,
                                   activeGradient: LinearGradient(
                                    colors: [Color(hex: "F16A23"), Color(hex: "FF8A3D")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                   )) {
                                       TextField("メール", text: $viewModel.email)
                                           .textInputAutocapitalization(.never)
                                           .keyboardType(.emailAddress)
                                           .focused($focusedField, equals: .email)
                                   }
                        
                        if let error = viewModel.emailSignupError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                    // 🔒 Password
                    VStack(alignment: .leading, spacing: 4) {
                        inputField(hasError: viewModel.passwordSignupError != nil,
                                   isFocused: focusedField == .password,
                                   activeGradient: LinearGradient(
                                    colors: [Color(hex: "F16A23"), Color(hex: "FF8A3D")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                   )) {
                                       SecureField("パスワード", text: $viewModel.password)
                                           .focused($focusedField, equals: .password)
                                   }
                        
                        if let error = viewModel.passwordSignupError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                    
                    // 👤 Username
                    VStack(alignment: .leading, spacing: 4) {
                        inputField(hasError: viewModel.usernameError != nil,
                                   isFocused: focusedField == .username,
                                   activeGradient: LinearGradient(
                                    colors: [Color(hex: "F16A23"), Color(hex: "FF8A3D")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                   )) {
                                       TextField("名前", text: $viewModel.username)
                                           .focused($focusedField, equals: .username)
                                   }
                        
                        if let error = viewModel.usernameError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                    // 🗾 Prefecture
                    Menu {
                        ForEach(japanesePrefectures, id: \.self) { option in
                            Button(option.kanjiName) {
                                viewModel.selectedPrefecture = option.kanjiName
                            }
                        }
                    } label: {
                        HStack {
                            Text(viewModel.selectedPrefecture)
                                .foregroundColor(.black)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 6)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 40)
                
                Button(action:{
                    Task{
                        let valid = await viewModel.validateInputSignup()
                        if valid {
                            viewModel.showAlertForView()
                        }
                    }
                    
                }){
                    Text("登録")
                        .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                        .font(.system(size: 17, weight: .bold))
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "F16A23"),
                                    Color(hex: "FF8A3D")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(14)
                        .shadow(
                            color: Color(hex: "F16A23").opacity(0.35),
                            radius: 10,
                            y: 5
                        )
                }
                
                Button(action:{
                    dismiss()
                }){
                    Text("戻る")
                        .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color.white)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "23B7F1"),
                                    Color(hex: "2FB7FF")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(
                            color: Color(hex: "23B7F1").opacity(0.35),
                            radius: 8,
                            y: 4
                        )
                }
                
                
            }
            .alert(item: $viewModel.alertItem) { item in
                Alert(
                    title: Text("通知"),
                    message: Text(item.message),
                    dismissButton: .default(Text("OK")) {
                        Task{
                            try await  viewModel.createUser()
                        }
                    }
                )
            }
            .navigationBarBackButtonHidden()
        }
        
    }
    func inputField<Content: View>(
        hasError: Bool,
        isFocused: Bool,
        activeGradient: LinearGradient,
        @ViewBuilder content: () -> Content
        
    ) -> some View {
        content()
            .padding()
            .background(Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        hasError
                        ? AnyShapeStyle(Color.red)
                        : isFocused
                        ? AnyShapeStyle(activeGradient)
                        : AnyShapeStyle(Color.gray.opacity(0.35)),
                        lineWidth: 2
                    )
            )
            .shadow(
                color: isFocused
                ? Color.orange.opacity(0.25)
                : .black.opacity(0.05),
                radius: isFocused ? 8 : 4
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}
private extension SignupView{
    var logoSection: some View{
        // 🧑 LOGO – HERO
        ZStack {
            // Shadow nền nhẹ
            Image("logo")
                .resizable()
                .scaledToFill()
                .frame(width: 130, height: 130)
                .clipShape(Circle())
        }
        .overlay(
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(hex: "F16A23"),
                            Color(hex: "23B7F1")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .padding(.bottom, 10)
    }
}

#Preview {
    SignupView()
}
