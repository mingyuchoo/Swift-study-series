# Web

## Vapor web server

### Create a project

- Name: Web01
- ORM: Y
- Templating: Y

```bash
$ brew install vapor
$ vapor new Web01
Cloning template... [Done]
Would you like to use Fluent (ORM)? (--fluent/--no-fluent)
y/n> y
fluent: Yes
db: SQLite
Would you like to use Leaf (templating)? (--leaf/--no-leaf)
y/n> y
leaf: Yes
Generating project files
Creating git repository
Adding first commit
Project Web01 has been created!
Use cd 'Web01' to enter the project directory
Then open your project, for example if using Xcode type open Package.swift or code . if using VSCode
```

### Run the server

```bash
$ cd Web01
$ swift run # or vapor run serve
```

### Test the server

```bash
$ curl http://localhost:8080
```
