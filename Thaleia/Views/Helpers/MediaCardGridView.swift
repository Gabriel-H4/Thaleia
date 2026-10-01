//
//  MediaCardGridView.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 7/30/26.
//

import SwiftUI

struct MediaCardGridView: View {

    @Environment(DataModel.self) var dataModel

    var body: some View {
        
        @Bindable var model = dataModel
        
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))]) {
            ForEach(model.discoveredMedia) { mediaItem in
                MediaCard(media: mediaItem)
                    .onTapGesture {
                        model.selectedMediaItem = mediaItem
                    }
            }
        }
        .padding()
    }
}


#Preview {
    MediaCardGridView()
        .environment(DataModel.mock)
}
