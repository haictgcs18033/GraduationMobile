//
//  AccountPage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import SwiftUI
import PhotosUI
import FirebaseAuth
struct AccountPage: View {
    @State private var name = ""
    @State private var nameError:String?
    @State private var email = ""
    @State private var emailError:String?
    @State private var age = ""
    @State private var ageError: String?
    @State private var weight = ""
    @State private var height = ""
    @Environment(\.dismiss) var dismiss
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @StateObject var vm = RegistrationViewModel()
    @EnvironmentObject var appState:AppState
    @State private var avatarUrl: URL?
    var defaultAvatar: some View {
        Circle()
            .fill(Color.gray.opacity(0.2))
            .frame(width: 150, height: 150)
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.gray)
            )
    }
    func validateInputsLogin() -> Bool {
        var isValid = true
        // Validate name
        if name.isEmpty {
            nameError = "名前を入力してください"
            isValid = false
        } else {
            nameError = nil
        }
        // Validate email
        if email.isEmpty {
            emailError = "メールを入力してください"
            isValid = false
        } else if !email.contains("@") {
            emailError = "有効なメールアドレスを入力してください"
            isValid = false
        } else {
            emailError = nil
        }
        // Validate tuổi
        if age.isEmpty {
            ageError = "年齢を入力してください"
            isValid = false
        } else if let ageInt = Int(age), (ageInt < 10 || ageInt > 100) {
            ageError = "有効な年齢を入力してください (10-100)"
            isValid = false
        } else {
            ageError = nil
        }
        
        return isValid
    }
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
    var body: some View {
        if vm.isLoading{
            ProgressView()
        }else{
            ScrollView{
                VStack{
                    ZStack {
                        // Avatar
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                                .overlay(
                                    Circle().stroke(Color.gray, lineWidth: 2)
                                )
                        }
                        // 2️⃣ Nếu có avatar URL từ server
                        else if let url = avatarUrl {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                case .failure(_):
                                    defaultAvatar
                                case .empty:
                                    ProgressView()
                                @unknown default:
                                    defaultAvatar
                                }
                            }
                            .frame(width: 150, height: 150)
                            .clipShape(Circle())
                        }
                        else {
                            defaultAvatar
                        }
                        
                        // Nút đổi ảnh (đè lên avatar)
                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .images
                        ) {
                            VStack {
                                Spacer()
                                Text("画像変更")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.black.opacity(0.6))
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                            .frame(width: 120, height: 120)
                        }
                    }
                    .onChange(of: selectedItem) { newItem in
                        guard let newItem else { return }
                        
                        Task {
                            if let data = try? await newItem.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                selectedImage = uiImage
                                
                            }
                        }
                    }
                    
                    VStack(alignment:.leading){
                        VStack(alignment: .leading,spacing: 5){
                            Text("名前")
                                .font(.system(size: 20))
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "F16A23"))
                            TextField("",text: $name)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray, lineWidth: 1)
                                )
                                .padding(.bottom,20)
                            if let error = nameError {
                                Text(error)
                                    .foregroundColor(.red)
                                    .font(.caption)
                                    .padding(.horizontal, 16)
                                    .fontWeight(.bold)
                                    .padding(.bottom,10)
                            }
                        }
                        VStack(alignment: .leading,spacing: 5){
                            Text("メール")
                                .font(.system(size: 20))
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "F16A23"))
                            TextField("",text: $email)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray, lineWidth: 1)
                                )
                                .padding(.bottom,20)
                            if let error = emailError {
                                Text(error)
                                    .foregroundColor(.red)
                                    .font(.caption)
                                    .padding(.horizontal, 16)
                                    .fontWeight(.bold)
                                    .padding(.bottom,10)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("年齢")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "F16A23"))
                            
                            TextField("例: 25", text: $age)
                                .keyboardType(.numberPad) // Hiện bàn phím số
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                                )
                            // Logic: Chỉ cho phép nhập số, không cho nhập chữ
                                .onChange(of: age) { newValue in
                                    let filtered = newValue.filter { "0123456789".contains($0) }
                                    if filtered != newValue {
                                        self.age = filtered
                                    }
                                }
                        }
                        .padding(.bottom, 10)
                        if let error = ageError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.bottom, 10)
                        }
                        VStack(alignment: .leading, spacing: 5){
                            Text("地域")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "F16A23"))
                            Menu {
                                ForEach(japanesePrefectures, id: \.self) { option in
                                    Button(option.kanjiName) {
                                        appState.userArea = option.kanjiName
                                    }
                                }
                            } label: {
                                HStack {
                                    Text( appState.userArea)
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
                        .padding(.bottom, 10)
                        
                        Button(action:{
                            // try await vm.updateAvatar(image: uiImage)
                            if validateInputsLogin(){
                                Task{
                                    try await vm.updateProfile(name: name, image: selectedImage,email:email,age:age,area: appState.userArea)
                                }
                            }
                            
                        }){
                            Text("更新")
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
                    }
                    .padding()
                    .navigationBarBackButtonHidden(true)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: {
                                dismiss()
                            }) {
                                HStack {
                                    Image(systemName: "chevron.left")   // Icon tuỳ chỉnh
                                    Text("戻る")                         // Text tuỳ chỉnh
                                }
                                .foregroundColor(.black)
                                .font(.system(size: 16, weight: .bold))
                            }
                        }
                    }
                }
                .onAppear{
                    Task{
                        guard let uid = Auth.auth().currentUser?.uid else {return}
                        try await appState.fetchUser(userId: uid)
                        try await appState.fetchUserArea()
                        if let urlString = appState.currentUserTakeImage?.avatar,
                           let url = URL(string: urlString) {
                            avatarUrl = url
                            
                        }
                        if let nameUser = appState.currentUserTakeImage?.name{
                            self.name = nameUser
                        }
                        if let userEmail = appState.currentUserTakeImage?.email{
                            self.email = userEmail
                        }
                        if let userAge = appState.currentUserTakeImage?.age {
                            self.age = "\(userAge)" // Chuyển từ Int/String trên Firebase về String cho TextField
                        }
                    }
                    
                }
                .alert("\(vm.accountMessage ?? "")", isPresented: $vm.showAccountMessage) {
                    Button("OK", role: .cancel) {
                        vm.showAccountMessage = false
                    }
                }
            }
            
        }
        
        
    }
}

#Preview {
    AccountPage()
}
