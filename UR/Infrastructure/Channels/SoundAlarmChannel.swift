import AVFoundation

final class SoundAlarmChannel {
    private var player: AVAudioPlayer?

    func fire(volume: Float) {
        guard player?.isPlaying != true else { return }

        let url = Bundle.main.url(forResource: "alarm", withExtension: "mp3")
            ?? URL(fileURLWithPath: "/System/Library/Sounds/Ping.aiff")

        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = volume
        player?.numberOfLoops = -1
        player?.play()
    }

    func stop() {
        player?.stop()
        player = nil
    }
}
