```bash
sudo apt  install ruby ruby-dev ruby-bundler
```

```
cd cmock
bundle install   # Ensures you have all RubyGems needed
cd test
rake             # Run all CMock self tests
```

ceedling

```
sudo apt install -y ruby-full build-essential
sudo gem install ceedling --no-document
```

mocking using cmock example
```
ruby cmock.rb --mock_path=./build/mocks ./src/my_header.h
```


```
cmake -S . -B build -G Ninja
cmake --build build
```
