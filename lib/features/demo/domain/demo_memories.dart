import '../../memory_bank/domain/memory_bank.dart';

/// The prototype's static session memories (server.js STATIC_MEMORIES): twelve
/// fixed photos with a description and three prompts each. Demo mode (admin
/// only) feeds them to the voice companion instead of the user's own bank.
///
/// The prototype's free-text dates (2020, Mid-1990s) are not ISO dates, so
/// they are appended to the description instead of itemDate.
///
/// Photos are bundled under assets/demo/ and referenced as `asset:<path>`.
/// The prototype's category keys (family, friends, travel, ...) do not exist
/// in the app's five categories, so they map to the closest one.
const demoMemoryAssetPrefix = 'asset:';

const demoMemories = <MemoryItem>[
  MemoryItem(
    id: 'demo-memory-01',
    category: 'person',
    title: 'Family Gathering – Eid Celebration',
    itemDate: null,
    description: 'A family gathering during Eid. The user is in the photo with his wife Huda, his son Adam, daughter Mariam, and granddaughter Karma.',
    photoPath: 'asset:assets/demo/1.jpg',
    questions: [
      'Who is sitting next to you in this family photo, and how long have you been married to Huda?',
      'What was the occasion for this family gathering, and which of your children and grandchildren were there?',
      'Can you tell me more about your granddaughter Karma and the special bond between her and her grandmother Huda?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-02',
    category: 'person',
    title: '40th Birthday Celebration',
    itemDate: null,
    description: 'A family celebration for the user\'s 40th birthday with children and son-in-law.',
    photoPath: 'asset:assets/demo/2.jpg',
    questions: [
      'How old did you turn in this birthday photo, and who celebrated with you?',
      'Can you remember the names of your children and your son-in-law who were present at your birthday?',
      'What made this 40th birthday celebration special for you?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-03',
    category: 'person',
    title: 'His Daughter – Mariam',
    itemDate: null,
    description: 'The user\'s daughter Mariam, her graduation, husband Yassin, and daughter Karma.',
    photoPath: 'asset:assets/demo/3.jpg',
    questions: [
      'What is your daughter\'s name, how old is she, and which college did she graduate from?',
      'Who is Mariam married to, and what is the name of her daughter?',
      'What is one of Mariam\'s favorite hobbies or talents?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-04',
    category: 'person',
    title: 'Huda with Her Grandchildren – Hurghada Trip',
    itemDate: null,
    description: 'Huda with grandchildren in Hurghada in 2020. (2020)',
    photoPath: 'asset:assets/demo/4.jpg',
    questions: [
      'Who are the two grandchildren in this photo with Huda?',
      'Where was this photo taken, and how long did your family spend there in 2020?',
      'What are some of your favorite memories from that family vacation in Hurghada?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-05',
    category: 'person',
    title: 'Childhood Friends',
    itemDate: null,
    description: 'Childhood friends Mohamed and Bassem with their wives.',
    photoPath: 'asset:assets/demo/5.jpg',
    questions: [
      'What are the names of your two childhood friends in this picture?',
      'Can you remember the names of their wives?',
      'Who took this photo, and what do you remember about that outing together?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-06',
    category: 'person',
    title: 'Seif\'s First Day at Kindergarten',
    itemDate: null,
    description: 'Grandson Seif on his first day at kindergarten.',
    photoPath: 'asset:assets/demo/6.jpg',
    questions: [
      'Who is the little boy in this picture, and what was the special occasion?',
      'How did Seif feel on his first day at kindergarten?',
      'Do you remember how you felt seeing your grandson start this new chapter of his life?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-07',
    category: 'person',
    title: 'Old Family Photo – 1990',
    itemDate: null,
    description: 'Family photo from 1990 with parents Sameera, Abdelrahman, and sister Seham. (1990)',
    photoPath: 'asset:assets/demo/7.jpg',
    questions: [
      'What are the names of your parents in this old family photo?',
      'What is the name of the little baby girl in the picture, and what is her relationship to you?',
      'When was this photo taken, and what do you remember about your family during that time?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-08',
    category: 'person',
    title: 'Adam\'s First Day at University',
    itemDate: null,
    description: 'Son Adam on his first day at university.',
    photoPath: 'asset:assets/demo/8.jpg',
    questions: [
      'Who is the young man in this photo, and what is his name?',
      'Which university and faculty did Adam join?',
      'Do you remember why you took this photo, and how did you feel on his first day at university?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-09',
    category: 'place',
    title: 'Ain Shams University',
    itemDate: null,
    description: 'Ain Shams University where he worked as a professor.',
    photoPath: 'asset:assets/demo/9.jpg',
    questions: [
      'What is the name of the university shown in this picture?',
      'Which faculty and department did you work in as a university professor?',
      'Why does Ain Shams University hold such a special place in your life?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-10',
    category: 'place',
    title: 'University Office',
    itemDate: null,
    description: 'His office at the university.',
    photoPath: 'asset:assets/demo/10.jpg',
    questions: [
      'What place is shown in this picture, and what was your purpose there?',
      'Between which activities did you usually spend your free time in this office?',
      'What did you enjoy most about working at Ain Shams University?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-11',
    category: 'place',
    title: 'Al Sahaba Mosque – Sharm El Sheikh',
    itemDate: null,
    description: 'Al Sahaba Mosque trip in Sharm El Sheikh.',
    photoPath: 'asset:assets/demo/11.jpg',
    questions: [
      'What is the name of this famous mosque, and in which city is it located?',
      'Who accompanied you on your one-week trip to Sharm El Sheikh?',
      'What made this trip one of the most memorable experiences of your life?',
    ],
  ),
  MemoryItem(
    id: 'demo-memory-12',
    category: 'person',
    title: 'Childhood Memories – With Seham',
    itemDate: null,
    description: 'Childhood photo with sister Seham. (Mid-1990s)',
    photoPath: 'asset:assets/demo/12.jpg',
    questions: [
      'Who is the little girl in this childhood photo, and what is her name?',
      'When and where was this photo taken, and what were you doing together?',
      'Is Seham still part of your life today, and can you tell me about her family?',
    ],
  ),
];
