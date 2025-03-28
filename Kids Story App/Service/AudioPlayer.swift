//
//  AudioPlayer.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-18.
//

import AVFoundation

class AudioPlayer: ObservableObject {
    var player: AVPlayer?

    func playAudio(from url: URL) {
        player = AVPlayer(url: url)
        player?.play()
    }
}
