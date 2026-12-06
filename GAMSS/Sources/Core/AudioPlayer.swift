//
//  AudioPlayer.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 11/30/26.
//



import AVFoundation

@MainActor
final class AudioPlayer {
    static let shared = AudioPlayer()

    private var player: AVAudioPlayer?

    private init() {
        guard let url = Bundle.main.url(
            forResource: "clicker_sound",
            withExtension: "mp3"
        ) else {
            Log.debug("음성 파일을 찾을 수 없습니다.")
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
        } catch {
            Log.debug("음성 파일 로드 실패: \(error)")
        }
    }

    func play() {
        player?.currentTime = 0
        player?.play()
    }
}


