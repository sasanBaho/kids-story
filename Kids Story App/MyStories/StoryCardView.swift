//
//  StoryCardView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-17.
//

import SwiftUI

struct StoryCardView: View {
    let story: StoryModel
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 8) {
           
            Text(!story.description.isEmpty ? story.description : story.title)
                .font(.headline)
                .foregroundColor(.mainDarkBlue)
            
            Text(story.text)
                .font(.body)
                .lineLimit(3)
            
            HStack {
                Text(story.language)
                    .font(.subheadline)
                    .foregroundColor(.mainGreen)
                
                Spacer()
                
                Text(story.created_date.dateValue(), style: .date)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 8)
    }
}

//#Preview {
//    StoryCardView(story: StoryModel(storyId: "", userId: "", created_date: TimeInterval, likes: 0, description: "A boy didn’t like sleep in his room alone but at the end he decided to sleep.", language: "English", title: "Jonathan's Brave Night", text: "Once upon a time, in a cozy little house, there lived a boy named Jonathan. Jonathan was a cheerful boy with bright blue eyes and a big smile. But there was one thing that made him feel a bit scared – he didn’t like sleeping alone in his room at night. Every time the sun went down, shadows danced on the walls, and Jonathan felt a tickle of fear in his tummy. One evening, after a fun day of playing with his friends, Jonathan knew it was time to snuggle into bed. As he walked to his room, the hallway seemed longer and creepier than usual. He peeked into his room and saw the shadows moving around, and he thought, “What if there are monsters hiding in the dark?” He hesitated and called for his mom, who came to give him a warm hug. “Don’t worry, sweetie,” said his mom, “you are braver than you think! Let’s make your room cozy and bright.” Together they put up twinkling fairy lights and arranged Jonathan's favorite stuffed animals around his bed. The room soon felt warm and friendly, like a bright starry night sky. As Jonathan snuggled under his blanket, he took a deep breath and looked at his twinkling lights. He thought about all the fun adventures he had during the day. “I can be brave,” he whispered to himself. So, with a big yawn, Jonathan closed his eyes and drifted off to sleep, dreaming of all the wonderful places he would visit tomorrow. And from that night on, Jonathan knew he could be brave even in the dark."))
//}
