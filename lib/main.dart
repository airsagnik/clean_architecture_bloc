import 'package:clean_architecture/core/platform/network_info.dart';
import 'package:clean_architecture/core/util/input_converter.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:clean_architecture/features/number_trivia/data/datasources/number_trivia_remote_datasource.dart';
import 'package:clean_architecture/features/number_trivia/data/repositories/number_trivia_repository_impl.dart';
import 'package:clean_architecture/features/number_trivia/domain/repositories/number_trivia_repository.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:clean_architecture/features/number_trivia/presentation/bloc/number_trivia_state.dart';
import 'package:data_connection_checker_tv/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/number_trivia/presentation/bloc/number_trivia_event.dart';

late SharedPreferences instance;
void main() async {
  instance = await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<NumberTriviaRepository>(
            create: (context) => NumberTriviaRepositoryImpl(
              remoteDataSource: NumberTriviaRemoteDatasourceImpl(
                client: Client(),
              ),
              localDataSource: NumberTriviaLocalDataSourceImpl(
                sharedPreferences: instance,
              ),
              networkInfo: NetworkInfoImpl(
                dataConnectionChecker: DataConnectionChecker(),
              ),
            ),
          ),
        ],
        child: BlocProvider(
          create: (_) => NumberTriviaBloc(
            Empty(),
            getRandomNumberTrivia: GetRandomNumberTrivia(
              repository: RepositoryProvider.of<NumberTriviaRepository>(
                context,
              ),
            ),
            getConcreteNumberTrivia: GetConcreteNumberTrivia(
              repository: RepositoryProvider.of<NumberTriviaRepository>(
                context,
              ),
            ),
            inputConverter: InputConverter(),
          ),
          child: const MyHomePage(title: 'Flutter Demo Home Page'),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late TextEditingController textEditingController;
  @override
  void initState() {
    super.initState();
    textEditingController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            BlocBuilder<NumberTriviaBloc, NumberTriviaState>(
              builder: (context, state) {
                if (state is Loading) {
                  return CircularProgressIndicator();
                } else if (state is Loaded) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.numberTrivia.text),
                      Text(
                        state.numberTrivia.number.toString(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  );
                } else {
                  return Text("Some error occurred");
                }
              },
            ),

            TextField(
              controller: textEditingController,
              decoration: InputDecoration(labelText: 'Enter number'),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    BlocProvider.of<NumberTriviaBloc>(
                      context,
                    ).add(GetTriviaRandomNumber());
                  },
                  child: Text("Random Number"),
                ),
                TextButton(
                  onPressed: () {
                    BlocProvider.of<NumberTriviaBloc>(context).add(
                      GetTriviaForConcreteNumber(
                        numberString: textEditingController.text,
                      ),
                    );
                  },
                  child: Text("Concrete Number"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
