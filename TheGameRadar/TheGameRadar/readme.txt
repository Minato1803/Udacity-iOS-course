Project: The Games Radar
---

**[Description]**
Game Radar is an application that allows users to track and search for games that are currently free or on sale. Users can view and add them to their wishlist or favorites list. These lists are stored in Core Data.

**[Features available in the app]**<br>
The app will have three main sections: Free To Play, Free To Redeem, and the Game Watchlist (including wishlist and favorited games).

    - Free To Play: Displays a list of free games. Initially, 10 items will be shown, with an additional 10 items loaded each time the user scrolls to the bottom of the page. Additionally, users can search for specific games using the search bar.

    - Free To Redeem: Shows a list of games on sale. Similar to Free To Play, 10 more items will be displayed each time the user scrolls. Users can also search using the search bar.

    - Game Watchlist: Displays two sections: wishlist games and favorited games. Users can see the number of games they have added to each section.

When users click on a specific game, depending on the type, two types of details will be shown:

    - F2P Detail: Displays detailed information about the game, including title, description, minimum system requirements, screenshots, etc. Clicking the floating button allows users to add the game to their favorites or wishlist.

    - F2R Detail: Displays detailed information about the game, including title, description, days left, etc. Clicking the floating button allows users to add the game to their favorites or wishlist.

    - Wishlist and Favorited Lists: Users can view the games they want to track or have favorited. They can swipe left to remove games from the list.
    
**[Environment and Libraries]**
Development Environment:

    - XCode Version 15.0 (15A240d)
    - iOS deployment target 17.0
    - Swift 5
Libraries Used:

    - ImageSlideShow: https://github.com/zvonicek/ImageSlideshow.git
    - TagListView: https://github.com/ElaWorkshop/TagListView.git
    - Partial source code from ActionButton: https://github.com/lourenco-marinho/ActionButton/tree/master

**[APIs Used]**
Free-To-Play Games Database API:
    - Documentation: https://www.freetogame.com/api-doc
    - Base Url: https://www.freetogame.com/api.
    - Rate Limitation: Please avoid doing more than 4 requests per second.
Free Games & Giveaways API:
    - Documentation: https://www.gamerpower.com/api-read
    - Base Url: https://gamerpower.com/api
    - Rate Limitation: Please avoid doing more than 4 requests per second.


**[Note]**
There are still many features I want to implement in this app. I will provide updates in the future:

    - Google Authentication: Implement Google Authentication to allow users to sign up and log in (using username & password or phone number).
    - Firebase Firestore: Use Firebase Firestore to store data related to users' wishlist and favorited games.
    - User Profile Section: Add a section to display user information (username, avatar, etc.).
    - E-sport Section: Add a section to track information about ongoing and upcoming e-sport matches. Use the APIs available at https://developers.pandascore.co/docs/introduction.
    - Bug Fixes: fix various display issues.
