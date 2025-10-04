# Stage 1: build
# ИЗПОЛЗВАМЕ ОФИЦИАЛНИЯ, СУПЕР СТАБИЛЕН ОБРАЗ
ARG CACHE_BUSTER=1
FROM elixir:1.15-alpine AS build

# Инсталираме нужните пакети за компилация и за Phoenix
RUN apk add --no-cache build-base git nodejs npm

# Инсталираме инсталатора на Phoenix
RUN mix local.hex --force && mix local.rebar --force
RUN mix archive.install hex phx_new --force

WORKDIR /app

# Копираме само файловете за зависимостите, за да използваме кеша на Docker
COPY mix.exs mix.lock ./
RUN mix deps.get --only prod

# ВТОРА СТЪПКА: Копираме целия код, включително config
RUN echo "Busting cache with value: ${CACHE_BUSTER}"
COPY . .

# ТРЕТА СТЪПКА: Изпълняваме deps.get отново, за да синхронизираме всичко
RUN mix deps.get

# Компилираме проекта
#RUN mix compile


# Stage 2: runtime
# ИЗПОЛЗВАМЕ СЪЩИЯ СТАБИЛЕН ОБРАЗ
FROM elixir:1.15-alpine AS app

# Инсталираме само нужните неща за работа, не за компилация
RUN apk add --no-cache openssl ncurses-libs git inotify-tools ffmpeg

WORKDIR /app

# Копираме компилираното приложение от 'build' етапа
COPY --from=build /app /app
COPY --from=build /root/.mix /root/.mix


# Задаваме променливи на средата
ENV MIX_ENV=dev
ENV PORT=4000

EXPOSE 4000

# Тази команда ще бъде презаписана от docker-compose.yml, но е добра практика да я има
CMD ["mix", "phx.server"]