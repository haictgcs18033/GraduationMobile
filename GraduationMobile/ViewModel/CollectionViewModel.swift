//
//  CollectionViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/29.
//

import Foundation
import AVFoundation
struct PokemonInfo: Codable {
    let name: String
    let url: String
}

struct ResultJson: Codable {
    let results: [PokemonInfo]?
}
struct PokemonJapan: Codable{
    let num:Int
    var en:String
    let ja:String
}
struct PokemonJson: Codable {
    let id : Int?
    let name: String?
    let sprites: Sprite?
}

struct Sprite: Codable {
    let back_default: String
}

struct Pokemon: Codable ,Identifiable,Equatable{
    let id : Int?
    let name: String?
    let imageUrl: URL?
    let ja : String?
}
class CollectionViewModel: ObservableObject {
    
    
    @Published var name: String = ""
    @Published var imageUrl: String = ""
    @Published var pokemonList: [Pokemon] = []
    var player: AVPlayer?
    var pokemonlistJapan:[PokemonJapan] = []
    
    func loadJSON(){
        // 1. Get the URL for the file in the bundle
        guard let url = Bundle.main.url(forResource: "pokemon_name_converter", withExtension: "json") else {
            print("JSON file not found")
            return
        }
        
        do {
            // 2. Load the data
            let data = try Data(contentsOf: url)
            
            // 3. Decode it
            let decoder = JSONDecoder()
            var pokemon = try decoder.decode([PokemonJapan].self, from: data)
            for i in 0..<pokemon.count {
                let name = pokemon[i].en
                if let first = name.first {
                    let lowered = String(first).lowercased() + name.dropFirst()
                    pokemon[i].en = lowered
                }
            }
            self.pokemonlistJapan = pokemon
            
        } catch {
            print("Error reading JSON: \(error)")
            
        }
    }
    
    func searchPokemon() async throws {
        guard let url = URL(string: "https://pokeapi.co/api/v2/pokemon?limit=100") else {
            return
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let result = try JSONDecoder().decode(ResultJson.self, from: data)

        guard let resultFromJson = result.results else { return }

        await MainActor.run {
            self.pokemonList.removeAll()
        }

        for item in resultFromJson {

            guard let detailURL = URL(string: item.url) else { continue }

            let (data2, _) = try await URLSession.shared.data(from: detailURL)
            let detail = try JSONDecoder().decode(PokemonJson.self, from: data2)
            // ✅ 1. Phải có tên + hình
            guard
                let id = detail.id,
                let name = detail.name,
                let image = detail.sprites?.back_default,
                let imageUrl = URL(string: image)
            else { continue }

            // ✅ 2. Phải có tên tiếng Nhật
            guard let japanName = pokemonlistJapan.first(where: {
                $0.en == name
            })?.ja else {
                continue
            }

            // ✅ 3. Chỉ khi đủ dữ liệu mới add
            let pokemon = Pokemon(
                id:id,
                name: name,
                imageUrl: imageUrl,
                ja: japanName
            )

            await MainActor.run {
                self.pokemonList.append(pokemon)
            }
        }
    }
}
