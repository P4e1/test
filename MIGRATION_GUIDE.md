# 🔄 Руководство по миграции с Android (Kotlin) на Flutter (Dart)

## Ключевые концептуальные различия

### 1. UI: XML vs Dart Code

**Android (Kotlin + XML):**
```xml
<!-- activity_main.xml -->
<LinearLayout>
    <TextView
        android:text="Hello"
        android:textSize="20sp" />
    <Button
        android:text="Click me"
        android:onClick="handleClick" />
</LinearLayout>
```

**Flutter (Dart):**
```dart
// main_screen.dart
Column(
  children: [
    Text(
      'Hello',
      style: TextStyle(fontSize: 20),
    ),
    ElevatedButton(
      onPressed: handleClick,
      child: Text('Click me'),
    ),
  ],
)
```

**Почему так?**
- В Flutter UI строится **декларативно** в коде
- Нет разделения на XML и код
- Проще рефакторинг и повторное использование

---

### 2. Activities/Fragments → Widgets

**Android:**
```kotlin
// MainActivity.kt
class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
    }
}
```

**Flutter:**
```dart
// main_screen.dart
class MainScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Main')),
      body: Center(child: Text('Content')),
    );
  }
}
```

**Различия:**
- `Activity` → `StatefulWidget` или `StatelessWidget`
- `Fragment` → обычный виджет
- Нет lifecycle методов типа `onCreate`, `onResume`
- Вместо этого есть `initState()`, `dispose()`

---

### 3. Navigation

**Android:**
```kotlin
// MainActivity.kt
val intent = Intent(this, ProfileActivity::class.java)
startActivity(intent)
```

**Flutter:**
```dart
// Простая навигация
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => ProfileScreen()),
);

// С именованными маршрутами
Navigator.pushNamed(context, '/profile');
```

**Навигация в табах:**
```dart
// Android FragmentManager → Flutter BottomNavigationBar
int _currentIndex = 0;

BottomNavigationBar(
  currentIndex: _currentIndex,
  onTap: (index) => setState(() => _currentIndex = index),
  items: [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ],
)
```

---

### 4. State Management

**Android (LiveData + ViewModel):**
```kotlin
class UserViewModel : ViewModel() {
    private val _user = MutableLiveData<User>()
    val user: LiveData<User> = _user
    
    fun loadUser() {
        _user.value = getUserFromApi()
    }
}

// В Activity
viewModel.user.observe(this) { user ->
    textView.text = user.name
}
```

**Flutter (Provider):**
```dart
class UserProvider extends ChangeNotifier {
  User? _user;
  User? get user => _user;
  
  void loadUser() {
    _user = getUserFromApi();
    notifyListeners(); // UI автоматически обновится
  }
}

// В виджете
Consumer<UserProvider>(
  builder: (context, provider, child) {
    return Text(provider.user?.name ?? 'No user');
  },
)
```

**Почему Provider, а не LiveData?**
- Проще и легче
- Меньше boilerplate кода
- Интегрирован с Flutter

---

### 5. Асинхронность

**Android:**
```kotlin
// Coroutines
viewModelScope.launch {
    val user = withContext(Dispatchers.IO) {
        apiService.getUser()
    }
    _user.value = user
}
```

**Flutter:**
```dart
// Future и async/await
Future<void> loadUser() async {
  final user = await apiService.getUser();
  setState(() {
    _user = user;
  });
}

// Или с FutureBuilder
FutureBuilder<User>(
  future: apiService.getUser(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return Text(snapshot.data!.name);
    }
    return CircularProgressIndicator();
  },
)
```

---

### 6. HTTP запросы

**Android (Retrofit):**
```kotlin
interface ApiService {
    @GET("users/me")
    suspend fun getUser(): User
}

// Использование
val user = apiService.getUser()
```

**Flutter (Dio + Retrofit):**
```dart
@RestApi()
abstract class ApiService {
  @GET('users/me')
  Future<User> getUser();
}

// Использование
final user = await apiService.getUser();
```

**Очень похоже!** Retrofit работает в обоих.

---

### 7. Хранение данных

**Android:**
```kotlin
// SharedPreferences
val prefs = context.getSharedPreferences("prefs", Context.MODE_PRIVATE)
prefs.edit().putString("token", token).apply()
val token = prefs.getString("token", null)
```

**Flutter:**
```dart
// shared_preferences
final prefs = await SharedPreferences.getInstance();
await prefs.setString('token', token);
final token = prefs.getString('token');

// Для токенов - безопаснее
final storage = FlutterSecureStorage();
await storage.write(key: 'token', value: token);
final token = await storage.read(key: 'token');
```

---

### 8. Списки (RecyclerView → ListView)

**Android:**
```kotlin
class CarAdapter : RecyclerView.Adapter<CarViewHolder>() {
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): CarViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.item_car, parent, false)
        return CarViewHolder(view)
    }
    
    override fun onBindViewHolder(holder: CarViewHolder, position: Int) {
        holder.bind(cars[position])
    }
}
```

**Flutter:**
```dart
ListView.builder(
  itemCount: cars.length,
  itemBuilder: (context, index) {
    final car = cars[index];
    return CarCard(car: car); // Просто виджет!
  },
)
```

**Намного проще!** Нет адаптеров, ViewHolder'ов.

---

### 9. Dependency Injection

**Android (Hilt/Dagger):**
```kotlin
@HiltViewModel
class UserViewModel @Inject constructor(
    private val repository: UserRepository
) : ViewModel()
```

**Flutter (Provider):**
```dart
// Просто передаем зависимости
MultiProvider(
  providers: [
    Provider(create: (_) => ApiService(dio)),
    ChangeNotifierProvider(create: (_) => UserProvider(apiService)),
  ],
  child: MyApp(),
)

// Получение
final provider = Provider.of<UserProvider>(context);
// или
final provider = context.read<UserProvider>();
```

**Проще!** Нет сложных DI фреймворков.

---

## 📊 Сравнительная таблица

| Концепция | Android | Flutter |
|-----------|---------|---------|
| UI | XML | Dart код |
| Activity | Activity | StatefulWidget |
| Fragment | Fragment | Widget |
| RecyclerView | Adapter + ViewHolder | ListView.builder |
| ViewModel | ViewModel + LiveData | Provider + ChangeNotifier |
| Coroutines | launch { } | async/await |
| Navigation | Intent / NavController | Navigator |
| Storage | SharedPreferences | shared_preferences |
| DI | Hilt/Dagger | Provider |
| Image loading | Glide/Picasso | cached_network_image |

---

## 💡 Главные преимущества Flutter

✅ **Один код для Android + iOS**
✅ **Hot Reload** - мгновенные изменения UI
✅ **Меньше boilerplate кода**
✅ **Декларативный UI проще для понимания**
✅ **Нет XML - всё в одном месте**
✅ **Богатая библиотека виджетов**

---

## 🎯 Что важно понять

1. **Flutter = виджеты всё**
   - Всё является виджетом (текст, кнопка, padding, даже анимации)
   
2. **Immutable UI**
   - UI не меняется, а пересоздаётся при изменении данных
   
3. **Декларативный подход**
   - Вы описываете КАК должен выглядеть UI, а не КАК его изменить
   
4. **Композиция важнее наследования**
   - Создавайте маленькие виджеты и комбинируйте их

---

## 🚀 Следующие шаги

После понимания этих концепций:
1. Изучите основные виджеты (Container, Column, Row, Stack)
2. Попрактикуйтесь с State Management (Provider)
3. Поймите Navigation
4. Освойте работу с API

**Совет:** Не пытайтесь думать по-Android в Flutter. Это разные парадигмы!
