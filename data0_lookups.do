********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
*           (F. Foliano, R. Riley, L. Brown; NBER/CRIW conference volume)
* Date    : 7 December 2026
* Author  : F. Foliano
* Purpose : Lookup files used by the other do-files, built from code:
*             - groupsons.dta: OTUS activity codes and the activity groups
*               used in the paper
*             - OTUSclock.dta: clock hour of each 5-minute diary slot
* Input   : none
* Output  : data/groupsons.dta, data/OTUSclock.dta
* Assumptions:
*   - The same activity codes are used for main (m_) and secondary (s1_)
*     activities, so s1_ = m_.
*   - Activity groups: 1 sleep, 2 personal care, 3 paid work away from
*     home, 4 paid work at home, 5 travel, 6 unpaid work, 7 unpaid care,
*     8 TV, 9 leisure, 10 wellbeing/fitness, 11 internet and social media,
*     12 other. Codes not listed here are set to group 9999 by the do-files
*     that use the lookup.
*   - Diaries start at 04:00: slot 1 = 04:00-04:05, ..., slot 288 =
*     03:55-04:00. hrs = clock hour in which the slot starts.
********************************************************************************

capture log close
log using "../log/data0_lookups.log", replace text
clear all
set more off

glo data "../data"

* activity code, activity group, activity label
clear
input int m_ byte group str110 label_act
   1   1 "Sleeping"
   2   2 "Washing, dressing, using the bathroom, or self-grooming"
   3   2 "Medication or other health-related care"
   4   2 "Eating"
   5   6 "Making food and drinks, cooking or washing up"
   6   6 "Making food and drinks, cooking"
   7   2 "Snacking"
   8   2 "Drinking"
   9   3 "Working"
  10   4 "Working from home, café or other workspace"
  11   4 "Working from home"
  12   3 "Working from a café or other workspace"
  13  12 "Providing childcare, cleaning or doing odd jobs for pay"
  14  12 "Leasing or renting things you own (excluding business)"
  15  12 "Using your private vehicle to earn money, including delivery services"
  16  12 "Showing your own house, flat or building to potential buyers"
  17  12 "Selling your things, apart from your home"
  18   5 "Travelling"
  19   6 "Cleaning, hoovering, tidying house, sorting the bins"
  20   6 "Using a dishwasher or washing up"
  21   6 "Ironing, washing, other laundry tasks or mending clothes"
  22   6 "Repairing, maintaining or making household goods, or vehicles"
  23   6 "Caring for or playing with pets (including walking the dog)"
  24   6 "Caring for or playing with pets"
  25   6 "Walking the dog"
  26   6 "Packing or unpacking, preparing for journey"
  27   6 "Arranging, sorting or unpacking household items (e.g. unpacking shopping, organising and clearing out storage or rooms)"
  28   6 "Lighting fire or cleaning fireplace, log burner or wood burning stove"
  29   6 "DIY or gardening"
  30   6 "Volunteering as part of a group, organisation, charity or sports club"
  31   7 "Feeding, washing, dressing or preparing meals for children"
  32   7 "Supporting, comforting or cuddling children"
  33   7 "Reading, playing with, or helping children with homework"
  34   7 "Reading to children"
  35   7 "Playing with children"
  36   7 "Helping children with homework (including home-schooling)"
  37   7 "Reading with children, helping with homework, doing other educational activities with children"
  38   7 "Homeschooling children"
  39   7 "Attending or watching a child's event or activity"
  40   7 "Teaching children life skills (including potty training, dressing, or tying shoelaces)"
  41   7 "Teaching children to develop, including writing, counting, role-play, cooking and baking"
  42   7 "Time with child in your care (secondary activity)"
  43   7 "Other childcare not elsewhere listed"
  44   7 "Time with an adult in your care (secondary activity)"
  45   7 "Helping, caring or looking after adults"
  46   6 "Buying something, shopping"
  47   6 "Browsing things to buy later"
  48   6 "Window shopping"
  49   6 "Browsing things to buy later, window shopping"
  50   6 "Queueing or waiting"
  51   6 "Banking, household errands, appointments including GP and dentist"
  52   6 "Financial tasks (e.g. banking), sorting out bills, household errands, appointments (including doctors, dentist or similar)"
  53   6 "Completing a document (e.g., job or university application, passport or benefit form or similar)"
  54   6 "Household administration tasks (e.g. banking, sorting out bills)"
  55   6 "Attending appointments or errands (e.g. doctor, vet, bank, hospital, haircut, beautician, garage, etc)"
  56   8 "Watching TV, Blu-ray or DVDs"
  57   8 "Streaming TV or videos on the internet for entertainment (e.g. Netflix, Now TV or YouTube)"
  58   8 "Watching TV and DVDs (including streaming, e.g., Sky, Netflix, Amazon prime, Disney+, YouTube etc)"
  59   9 "On a work break (e.g. lunch)"
  60   9 "Listening to music, podcasts, audiobooks, talk shows, radio or news"
  61  11 "Browsing internet"
  62  11 "Checking email"
  63  11 "Checking or using social media"
  64   9 "Reading books, magazines or newspapers"
  65   9 "Socialising, spending time with friends, family, neighbours and colleagues"
  66  11 "Telephoning (or video calling), emailing, texting or writing letters"
  67   9 "Playing games or computer gaming"
  68   9 "Visits to cinema, theatre, concerts, sporting events, museums, galleries, library etc"
  69   9 "Hobbies and other leisure activities"
  70   1 "Resting (doing nothing) or in bed not asleep"
  71  11 "Just talking with spouse, children or parents, family, friends or neighbours"
  72  11 "Attending religious event or meeting"
  73  11 "Attending a political meeting"
  74  11 "Attending a meeting or an event"
  75  11 "Checking phone or tablet"
  76  11 "Having a conversation"
  77   9 "Taking other form of leisure time"
  78  10 "Gym, fitness or exercise classes"
  79  10 "Running or jogging"
  80  10 "Playing team sports"
  81  10 "Playing other sports and exercising"
  82  10 "Going for a walk as exercise"
  83  10 "Cycling"
  84  10 "Meditating, having a massage, spa or well-being treatments"
  85  10 "Other health or well-being activity"
  86  11 "Attending formal education, lectures, classes, university (not for leisure)"
  87  11 "Attending formal education or taking a course"
  88  11 "Taking a course for fun"
  89  11 "Studying, revising or doing homework"
  90  11 "Learning or teaching yourself a skill not involving taught classes"
  91  11 "Writing online public blogs or reviews"
  92  11 "Writing open source software for public"
  93  11 "Creating or coding a website"
  94  11 "Writing online or creating content for public"
  95  11 "Assisting others online e.g. on a forum"
  96  11 "Supporting a cause on social media or petition website"
  97  11 "Using a device for directions"
  98  11 "Finding guidance on internet e.g. on YouTube or websites"
  99  11 "Using a computer for other purposes (not elsewhere listed)"
 100  11 "On computer (no main purpose)"
 101  11 "Using a computer or laptop, going online"
 102  11 "Other computer or laptop use (e.g. creating or coding a website, writing online or creating content for public, assisting others online)"
 103  11 "Praying"
 104  11 "Smoking or vaping"
 105  11 "Completing the time-use diary"
 106   5 "Travelling to or from paid work (e.g. commuting, to attend a conference, to visit clients)"
 107   5 "Travelling to or from unpaid work (e.g. caring for others, volunteering)"
 108   5 "Travelling to or from a shop (e.g. supermarket, garden centres, takeaways)"
 109   5 "Travelling to or from socialising with others outside a private home (e.g. restaurant, pub, park)"
 110   5 "Travelling to escort children to or from childcare or school"
 111   5 "Travelling to or from another place (e.g. holiday, visiting family or friends, escorting others, medical centre, dentist, gym, appointments or errands)"
 112   6 "DIY"
 113   6 "Gardening"
 114  11 "Having a conversation (include telephone and video calling)"
 115  11 "Writing, texting or emailing"
 199  11 "Other activities not listed (if private time then please write 'personal')"
end
gen int s1_ = m_
order m_ s1_ label_act group
compress
isid m_
label var m_        "OTUS activity code"
label var s1_       "OTUS activity code (for merging secondary activities)"
label var label_act "Activity"
label var group     "Activity group"
count
save "$data/groupsons.dta", replace

* clock hour of each 5-minute slot
clear
set obs 288
gen int  act = _n
gen byte hrs = mod(4 + floor((act - 1) / 12), 24)
label var act "Diary slot (1 = 04:00-04:05)"
label var hrs "Clock hour in which the slot starts"
save "$data/OTUSclock.dta", replace

log close
