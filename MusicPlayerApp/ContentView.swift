import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = MusicPlayerViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                
                // Now Playing Info
                VStack {
                    Text(viewModel.currentSongTitle)
                        .font(.title2)
                        .fontWeight(.bold)
                        .lineLimit(1)
                    
                    Text(viewModel.currentSongArtist)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .frame(height: 60)
                
                // Progress Bar
                VStack {
                    ProgressView(value: viewModel.playbackProgress)
                    
                    HStack {
                        Text(viewModel.currentTimeText)
                        Spacer()
                        Text(viewModel.durationText)
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Playback Controls
                HStack(spacing: 40) {
                    Button(action: viewModel.previousButtonTapped) {
                        Image(systemName: "backward.fill")
                            .font(.largeTitle)
                    }
                    
                    Button(action: viewModel.playPauseTapped) {
                        Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 70))
                    }
                    
                    Button(action: viewModel.nextButtonTapped) {
                        Image(systemName: "forward.fill")
                            .font(.largeTitle)
                    }
                }
                .foregroundColor(.primary)
                
                // Playlist
                List {
                    if viewModel.isLoading {
                        ProgressView("Loading Songs...")
                            .frame(maxWidth: .infinity)
                    } else {
                        ForEach(viewModel.playlist) { song in
                            Button(action: {
                                viewModel.selectTrack(song: song)
                            }) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(song.title)
                                            .fontWeight(.semibold)
                                        Text(song.artist)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if song.title == viewModel.currentSongTitle {
                                        Image(systemName: "waveform")
                                            .foregroundColor(.accentColor)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .onMove(perform: viewModel.moveTrack)
                    }
                }
                .listStyle(PlainListStyle())
                .navigationTitle("Music Player")
                .toolbar {
                    EditButton()
                }
            }
            .padding(.top)
        }
    }
}

#Preview {
    ContentView()
}
